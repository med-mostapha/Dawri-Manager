import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/match_details_page.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/match_card.dart';
import 'package:tournament_organizer/widgets/next_round_dialog.dart';
import 'package:tournament_organizer/widgets/section_header.dart';
import 'package:tournament_organizer/widgets/status_chip.dart';

class MatchesPage extends StatefulWidget {
  final Tournament tournament;

  /// Injectable for tests; the app uses [DatabaseHelper.instance].
  final DatabaseHelper? databaseHelper;

  const MatchesPage({super.key, required this.tournament, this.databaseHelper});

  @override
  State<MatchesPage> createState() => _MatchesTabState();
}

class _MatchesTabState extends State<MatchesPage> {
  late final DatabaseHelper _databaseHelper =
      widget.databaseHelper ?? DatabaseHelper.instance;
  List<Match>? _knockoutPreview;

  List<Match> _matches = [];
  Map<int, String> _teamNames = {};
  Map<int, List<Goal>> _goalsByMatch = {};
  bool _isLoading = true;
  bool _isGenerating = false;
  String? _error;

  /// Knockout only: a finished round whose winners still need a next round.
  int? _roundReadyToAdvance;

  /// Knockout only: the winner of the finished final.
  int? _championTeamId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final tournamentId = widget.tournament.id!;

      final results = await Future.wait([
        _databaseHelper.getTeamsByTournament(tournamentId),
        _databaseHelper.getMatchesByTournament(tournamentId),
        _databaseHelper.getGoalsByTournament(tournamentId),
      ]);

      final teams = results[0] as List<Team>;
      final matches = results[1] as List<Match>;
      final goals = results[2] as List<Goal>;

      final goalsByMatch = <int, List<Goal>>{};

      for (final goal in goals) {
        goalsByMatch.putIfAbsent(goal.matchId, () => []).add(goal);
      }

      if (!mounted) return;

      final tournamentViewModel = context.read<TournamentViewModel>();
      final roundReadyToAdvance = await tournamentViewModel
          .findRoundReadyToAdvance(widget.tournament);
      final championTeamId = await tournamentViewModel.findChampion(
        widget.tournament,
      );

      if (!mounted) return;

      setState(() {
        _roundReadyToAdvance = roundReadyToAdvance;
        _championTeamId = championTeamId;
        _teamNames = {
          for (final team in teams)
            if (team.id != null) team.id!: team.name,
        };

        _matches = matches;
        _goalsByMatch = goalsByMatch;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = S.of(context).errorLoadFailed;
        _isLoading = false;
      });
    }
  }

  Future<void> _generateSchedule() async {
    if (_isGenerating) return;

    setState(() => _isGenerating = true);

    final success = await context.read<TournamentViewModel>().generateSchedule(
      widget.tournament,
    );

    if (!mounted) return;

    if (success) {
      await _loadData();
    } else {
      final viewModel = context.read<TournamentViewModel>();
      final error = viewModel.error;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error?.message(S.of(context)) ??
                S.of(context).failedGenerateSchedule,
          ),
        ),
      );

      viewModel.clearError();
    }

    if (mounted) {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _generateKnockoutDraw() async {
    if (_isGenerating) return;

    setState(() => _isGenerating = true);

    final viewModel = context.read<TournamentViewModel>();

    final matches = await viewModel.generateKnockoutDraw(widget.tournament);

    if (!mounted) return;

    if (matches != null) {
      setState(() => _knockoutPreview = matches);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (viewModel.error ?? AppError.unexpected).message(S.of(context)),
          ),
        ),
      );
      viewModel.clearError();
    }

    setState(() => _isGenerating = false);
  }

  Future<void> _reshuffleKnockoutDraw() async {
    await _generateKnockoutDraw();
  }

  Future<void> _confirmKnockoutDraw() async {
    final preview = _knockoutPreview;

    if (preview == null || _isGenerating) return;

    setState(() => _isGenerating = true);

    final viewModel = context.read<TournamentViewModel>();

    final success = await viewModel.confirmKnockoutDraw(
      widget.tournament,
      preview,
    );

    if (!mounted) return;

    if (success) {
      setState(() => _knockoutPreview = null);
      await _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (viewModel.error ?? AppError.saveFailed).message(S.of(context)),
          ),
        ),
      );
      viewModel.clearError();
    }

    if (mounted) {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _createNextRound(int round) async {
    if (_isGenerating) return;

    setState(() => _isGenerating = true);

    final created = await showNextRoundFlow(context, widget.tournament, round);

    if (!mounted) return;

    setState(() => _isGenerating = false);

    if (created) {
      await _loadData();
    }
  }

  Future<void> _openMatchDetails(Match match) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MatchDetailsPage(
          match: match,
          tournament: widget.tournament,
          databaseHelper: widget.databaseHelper,
        ),
      ),
    );

    if (!mounted) return;

    await _loadData();
  }

  Map<int, List<Match>> _groupMatchesByRound() {
    final rounds = <int, List<Match>>{};

    for (final match in _matches) {
      rounds.putIfAbsent(match.roundNumber, () => []).add(match);
    }

    return rounds;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _buildErrorState();
    }

    final isKnockout = widget.tournament.matchType == MatchType.knockout;

    if (isKnockout && _matches.isEmpty && _knockoutPreview != null) {
      return _buildKnockoutPreview();
    }

    if (_matches.isEmpty) {
      return _buildEmptyState();
    }

    final rounds = _groupMatchesByRound();
    final roundNumbers = rounds.keys.toList()..sort();

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          MediaQuery.of(context).padding.bottom + AppSpacing.fabClearance,
        ),
        children: [
          _buildMatchesHeader(),
          const SizedBox(height: AppSpacing.sm),
          if (_championTeamId != null) _buildChampionBanner(_championTeamId!),
          if (_roundReadyToAdvance != null)
            _buildNextRoundCard(_roundReadyToAdvance!),
          for (final roundNumber in roundNumbers) ...[
            _buildRoundTitle(roundNumber, rounds[roundNumber]!),
            for (final match in rounds[roundNumber]!) _buildMatchCard(match),
          ],
        ],
      ),
    );
  }

  Widget _buildKnockoutPreview() {
    final matches = _knockoutPreview!;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          S.of(context).knockoutDrawPreview,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          S.of(context).reviewFirstRound,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final match in matches) _buildMatchCard(match, tappable: false),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: _isGenerating ? null : _reshuffleKnockoutDraw,
          icon: const Icon(Icons.shuffle),
          label: Text(S.of(context).reshuffle),
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          onPressed: _isGenerating ? null : _confirmKnockoutDraw,
          icon: const Icon(Icons.check),
          label: Text(S.of(context).confirmDraw),
        ),
        if (_isGenerating)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildChampionBanner(int teamId) {
    final status = context.statusColors;
    final teamName = _teamNames[teamId] ?? S.of(context).unknownTeam;

    return Card(
      key: const ValueKey('championBanner'),
      color: status.leaderContainer,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ListTile(
        leading: Icon(Icons.emoji_events, color: status.leaderGold, size: 32),
        title: Text(
          S.of(context).championBanner(teamName),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: status.onLeaderContainer),
        ),
      ),
    );
  }

  Widget _buildNextRoundCard(int round) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      key: const ValueKey('nextRoundCard'),
      color: colors.secondaryContainer,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              S.of(context).roundFinishedReadyForNext(round),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSecondaryContainer),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              onPressed: _isGenerating ? null : () => _createNextRound(round),
              icon: const Icon(Icons.arrow_forward),
              label: Text(S.of(context).createNextRound),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchesHeader() {
    return SectionHeader(
      icon: Icons.calendar_month_outlined,
      title: S.of(context).matchesCount(_matches.length),
      trailing: IconButton(
        tooltip: S.of(context).refresh,
        onPressed: _loadData,
        icon: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildRoundTitle(int roundNumber, List<Match> matches) {
    final s = S.of(context);
    final finishedCount = matches
        .where((match) => match.status == MatchStatus.finished)
        .length;
    final allFinished = finishedCount == matches.length;

    final label = allFinished
        ? s.roundCompleted
        : finishedCount == 0
        ? s.roundUpcoming
        : s.roundInProgress;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
      child: Row(
        children: [
          Flexible(
            child: Text(
              s.roundTitle(roundNumber),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StatusChip(
            key: ValueKey('roundStatus-$roundNumber'),
            finished: allFinished,
            label: label,
          ),
        ],
      ),
    );
  }

  Widget _buildMatchCard(Match match, {bool tappable = true}) {
    final s = S.of(context);
    final isFinished = match.status == MatchStatus.finished;
    final goals = match.id == null ? <Goal>[] : _goalsByMatch[match.id!] ?? [];

    final winner = !isFinished || match.winnerTeamId == null
        ? null
        : match.winnerTeamId == match.homeTeamId
        ? MatchWinner.home
        : match.winnerTeamId == match.awayTeamId
        ? MatchWinner.away
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: MatchCard(
        key: match.id == null ? null : ValueKey('match-${match.id}'),
        homeName: _teamNames[match.homeTeamId] ?? s.unknownTeam,
        awayName: _teamNames[match.awayTeamId] ?? s.unknownTeam,
        isFinished: isFinished,
        homeScore: goals.where((g) => g.teamId == match.homeTeamId).length,
        awayScore: goals.where((g) => g.teamId == match.awayTeamId).length,
        winner: winner,
        onTap: tappable ? () => _openMatchDetails(match) : null,
      ),
    );
  }

  Widget _buildEmptyState() {
    final s = S.of(context);
    final isKnockout = widget.tournament.matchType == MatchType.knockout;

    return EmptyState(
      icon: Icons.calendar_month_outlined,
      title: s.noMatchesYet,
      hint: s.addTwoTeamsToGenerateSchedule,
      action: FilledButton.icon(
        onPressed: _isGenerating
            ? null
            : isKnockout
            ? _generateKnockoutDraw
            : _generateSchedule,
        icon: _isGenerating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.auto_awesome),
        label: Text(
          _isGenerating
              ? s.generating
              : isKnockout
              ? s.generateDraw
              : s.generateSchedule,
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return ErrorState(message: _error!, onRetry: _loadData);
  }
}
