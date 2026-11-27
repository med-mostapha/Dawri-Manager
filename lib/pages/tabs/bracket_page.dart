import 'package:flutter/material.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/match_card.dart';
import 'package:tournament_organizer/widgets/section_header.dart';

class BracketPage extends StatefulWidget {
  final Tournament tournament;

  /// Injectable for tests; the app uses [DatabaseHelper.instance].
  final DatabaseHelper? databaseHelper;

  const BracketPage({super.key, required this.tournament, this.databaseHelper});

  @override
  State<BracketPage> createState() => _BracketPageState();
}

class _BracketPageState extends State<BracketPage> {
  late final DatabaseHelper _databaseHelper =
      widget.databaseHelper ?? DatabaseHelper.instance;

  List<Match> _matches = [];
  Map<int, String> _teamNames = {};
  Map<int, List<Goal>> _goalsByMatch = {};

  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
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

      setState(() {
        _teamNames = {
          for (final team in teams)
            if (team.id != null) team.id!: team.name,
        };
        _matches = matches;
        _goalsByMatch = goalsByMatch;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Failed to load bracket: $error');

      if (!mounted) return;

      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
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
    final s = S.of(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError) {
      return ErrorState(message: s.errorLoadFailed, onRetry: _loadData);
    }

    if (_matches.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: AppSpacing.xl * 2),
            EmptyState(
              icon: Icons.account_tree_outlined,
              title: s.noMatchesYet,
            ),
          ],
        ),
      );
    }

    final rounds = _groupMatchesByRound();
    final roundNumbers = rounds.keys.toList()..sort();

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SectionHeader(
              icon: Icons.account_tree_outlined,
              title: s.bracket,
              trailing: IconButton(
                tooltip: s.refresh,
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              MediaQuery.of(context).padding.bottom + AppSpacing.fabClearance,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, roundNumber) in roundNumbers.indexed) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.md),
                  _buildRoundColumn(roundNumber, rounds[roundNumber]!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundColumn(int roundNumber, List<Match> matches) {
    return SizedBox(
      width: AppSpacing.bracketColumnWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              S.of(context).roundTitle(roundNumber),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final match in matches)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _buildMatchCard(match),
            ),
        ],
      ),
    );
  }

  Widget _buildMatchCard(Match match) {
    final s = S.of(context);
    final goals = match.id == null ? <Goal>[] : _goalsByMatch[match.id!] ?? [];
    final isFinished = match.status == MatchStatus.finished;

    return BracketMatchCard(
      key: match.id == null ? null : ValueKey('bracket-${match.id}'),
      homeName: _teamNames[match.homeTeamId] ?? s.unknownTeam,
      awayName: _teamNames[match.awayTeamId] ?? s.unknownTeam,
      isFinished: isFinished,
      homeScore: goals.where((g) => g.teamId == match.homeTeamId).length,
      awayScore: goals.where((g) => g.teamId == match.awayTeamId).length,
      winner: !isFinished
          ? null
          : match.winnerTeamId == match.homeTeamId
          ? MatchWinner.home
          : match.winnerTeamId == match.awayTeamId
          ? MatchWinner.away
          : null,
    );
  }
}
