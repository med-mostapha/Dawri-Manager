import 'package:flutter/material.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';

class BracketPage extends StatefulWidget {
  final Tournament tournament;

  const BracketPage({super.key, required this.tournament});

  @override
  State<BracketPage> createState() => _BracketPageState();
}

class _BracketPageState extends State<BracketPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError) {
      return Center(
        child: OutlinedButton.icon(
          onPressed: _loadData,
          icon: const Icon(Icons.refresh),
          label: Text(S.of(context).retry),
        ),
      );
    }

    if (_matches.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),

          children: [
            const SizedBox(height: 100),
            const Icon(
              Icons.account_tree_outlined,
              size: 56,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                S.of(context).noMatchesYet,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.account_tree_outlined),
                const SizedBox(width: 8),
                Text(
                  S.of(context).bracket,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: S.of(context).refresh,
                  onPressed: _loadData,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final roundNumber in roundNumbers)
                  _buildRoundColumn(roundNumber, rounds[roundNumber]!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundColumn(int roundNumber, List<Match> matches) {
    return SizedBox(
      width: 260,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(context).padding.bottom + 100,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                S.of(context).roundTitle(roundNumber),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            for (final match in matches) _buildMatchCard(match),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchCard(Match match) {
    final goals = match.id == null ? <Goal>[] : _goalsByMatch[match.id!] ?? [];

    final homeScore = goals
        .where((goal) => goal.teamId == match.homeTeamId)
        .length;

    final awayScore = goals
        .where((goal) => goal.teamId == match.awayTeamId)
        .length;

    final isFinished = match.status == MatchStatus.finished;
    final homeWon = isFinished && match.winnerTeamId == match.homeTeamId;
    final awayWon = isFinished && match.winnerTeamId == match.awayTeamId;

    final homeTeam = _teamNames[match.homeTeamId] ?? S.of(context).unknownTeam;
    final awayTeam = _teamNames[match.awayTeamId] ?? S.of(context).unknownTeam;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildTeamRow(
            teamName: homeTeam,
            score: homeScore,
            isWinner: homeWon,
            isFinished: isFinished,
          ),
          Divider(height: 1, color: Theme.of(context).dividerColor),
          _buildTeamRow(
            teamName: awayTeam,
            score: awayScore,
            isWinner: awayWon,
            isFinished: isFinished,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Icon(
                  isFinished ? Icons.check_circle_outline : Icons.schedule,
                  size: 14,
                  color: isFinished ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 6),
                Text(
                  isFinished ? S.of(context).finished : S.of(context).scheduled,
                  style: TextStyle(
                    fontSize: 11,
                    color: isFinished ? Colors.green : Colors.grey,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamRow({
    required String teamName,
    required int score,
    required bool isWinner,
    required bool isFinished,
  }) {
    return Container(
      color: isWinner ? Theme.of(context).colorScheme.primaryContainer : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          if (isWinner)
            Icon(
              Icons.arrow_forward,
              size: 16,
              color: Theme.of(context).colorScheme.primary,
            )
          else
            const SizedBox(width: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teamName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: isWinner ? FontWeight.bold : FontWeight.normal,
                color: isWinner ? Theme.of(context).colorScheme.primary : null,
              ),
            ),
          ),
          if (isFinished)
            Text(
              '$score',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isWinner ? Theme.of(context).colorScheme.primary : null,
              ),
            ),
        ],
      ),
    );
  }
}
