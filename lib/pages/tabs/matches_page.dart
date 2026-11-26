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
import 'package:tournament_organizer/widgets/next_round_dialog.dart';

class MatchesPage extends StatefulWidget {
  final Tournament tournament;

  const MatchesPage({super.key, required this.tournament});

  @override
  State<MatchesPage> createState() => _MatchesTabState();
}

class _MatchesTabState extends State<MatchesPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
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
      ]);

      final teams = results[0] as List<Team>;
      final matches = results[1] as List<Match>;

      final matchesWithIds = matches
          .where((match) => match.id != null)
          .toList();

      final goalsLists = await Future.wait(
        matchesWithIds.map(
          (match) => _databaseHelper.getGoalsByMatch(match.id!),
        ),
      );

      final goalsByMatch = <int, List<Goal>>{};

      for (var i = 0; i < matchesWithIds.length; i++) {
        goalsByMatch[matchesWithIds[i].id!] = goalsLists[i];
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
        builder: (context) =>
            MatchDetailsPage(match: match, tournament: widget.tournament),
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
          16,
          16,
          16,
          MediaQuery.of(context).padding.bottom + 100,
        ),
        children: [
          _buildMatchesHeader(),
          const SizedBox(height: 8),
          if (_championTeamId != null) _buildChampionBanner(_championTeamId!),
          if (_roundReadyToAdvance != null)
            _buildNextRoundCard(_roundReadyToAdvance!),
          for (final roundNumber in roundNumbers) ...[
            _buildRoundTitle(roundNumber),
            for (final match in rounds[roundNumber]!) _buildMatchCard(match),
          ],
        ],
      ),
    );
  }

  Widget _buildKnockoutPreview() {
    final matches = _knockoutPreview!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          S.of(context).knockoutDrawPreview,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(S.of(context).reviewFirstRound, textAlign: TextAlign.center),
        const SizedBox(height: 20),

        for (int i = 0; i < matches.length; i++) ...[
          _buildMatchCard(matches[i]),
        ],

        const SizedBox(height: 20),

        OutlinedButton.icon(
          onPressed: _isGenerating ? null : _reshuffleKnockoutDraw,
          icon: const Icon(Icons.shuffle),
          label: Text(S.of(context).reshuffle),
        ),

        const SizedBox(height: 8),

        FilledButton.icon(
          onPressed: _isGenerating ? null : _confirmKnockoutDraw,
          icon: const Icon(Icons.check),
          label: Text(S.of(context).confirmDraw),
        ),

        if (_isGenerating)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildChampionBanner(int teamId) {
    final colors = Theme.of(context).colorScheme;
    final teamName = _teamNames[teamId] ?? S.of(context).unknownTeam;

    return Card(
      key: const ValueKey('championBanner'),
      color: colors.primaryContainer,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(Icons.emoji_events, color: colors.onPrimaryContainer),
        title: Text(
          S.of(context).championBanner(teamName),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
  }

  Widget _buildNextRoundCard(int round) {
    return Card(
      key: const ValueKey('nextRoundCard'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(S.of(context).roundFinishedReadyForNext(round)),
            const SizedBox(height: 8),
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
    return Row(
      children: [
        const Icon(Icons.calendar_month_outlined),
        const SizedBox(width: 8),
        Text(
          S.of(context).matchesCount(_matches.length),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        IconButton(
          tooltip: S.of(context).refresh,
          onPressed: _loadData,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget _buildRoundTitle(int roundNumber) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        S.of(context).roundTitle(roundNumber),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMatchCard(Match match) {
    final homeTeam = _teamNames[match.homeTeamId] ?? S.of(context).unknownTeam;
    final awayTeam = _teamNames[match.awayTeamId] ?? S.of(context).unknownTeam;

    final isFinished = match.status == MatchStatus.finished;
    final homeWon = isFinished && match.winnerTeamId == match.homeTeamId;
    final awayWon = isFinished && match.winnerTeamId == match.awayTeamId;

    final goals = match.id == null ? <Goal>[] : _goalsByMatch[match.id!] ?? [];

    final homeScore = goals
        .where((goal) => goal.teamId == match.homeTeamId)
        .length;

    final awayScore = goals
        .where((goal) => goal.teamId == match.awayTeamId)
        .length;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openMatchDetails(match),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      homeTeam,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (homeWon)
                      Container(width: 35, height: 2, color: Colors.black),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    Text(
                      isFinished ? '$homeScore - $awayScore' : S.of(context).vs,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isFinished
                          ? S.of(context).finished
                          : S.of(context).scheduled,
                      style: TextStyle(
                        fontSize: 11,
                        color: isFinished ? Colors.green : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      awayTeam,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (awayWon)
                      Container(width: 35, height: 2, color: Colors.black),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 56,
              color: Colors.grey,
            ),
            const SizedBox(height: 12),
            Text(
              S.of(context).noMatchesYet,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              S.of(context).addTwoTeamsToGenerateSchedule,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isGenerating
                  ? null
                  : widget.tournament.matchType == MatchType.knockout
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
                    ? S.of(context).generating
                    : widget.tournament.matchType == MatchType.knockout
                    ? S.of(context).generateDraw
                    : S.of(context).generateSchedule,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error!),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _loadData,
            child: Text(S.of(context).retry),
          ),
        ],
      ),
    );
  }
}
