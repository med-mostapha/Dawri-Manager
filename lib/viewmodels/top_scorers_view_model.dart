import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/app_error.dart';
import '../models/match.dart';
import '../models/player.dart';
import '../models/top_scorer.dart';

class TopScorersViewModel extends ChangeNotifier {
  final DatabaseHelper _databaseHelper;

  TopScorersViewModel(this._databaseHelper);

  List<TopScorer> _topScorers = [];
  bool _isLoading = false;
  AppError? _error;

  List<TopScorer> get topScorers => List.unmodifiable(_topScorers);
  bool get isLoading => _isLoading;
  AppError? get error => _error;

  Future<void> loadTopScorers(int tournamentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final teams = await _databaseHelper.getTeamsByTournament(tournamentId);

      final matches = await _databaseHelper.getMatchesByTournament(
        tournamentId,
      );

      // Only goals from finished matches count.
      final finishedMatchIds = matches
          .where((match) => match.status == MatchStatus.finished)
          .map((match) => match.id)
          .toSet();

      final goals = (await _databaseHelper.getGoalsByTournament(tournamentId))
          .where((goal) => finishedMatchIds.contains(goal.matchId));

      final goalCounts = <int, int>{};

      for (final goal in goals) {
        goalCounts.update(
          goal.playerId,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }

      final players = await _databaseHelper.getPlayersByTournament(
        tournamentId,
      );
      final playersById = <int, Player>{
        for (final player in players)
          if (player.id != null) player.id!: player,
      };
      final scorers = <TopScorer>[];

      final teamsById = {
        for (final team in teams)
          if (team.id != null) team.id!: team,
      };

      for (final entry in goalCounts.entries) {
        final player = playersById[entry.key];

        if (player == null) continue;

        final team = teamsById[player.teamId];

        if (team == null) continue;

        scorers.add(
          TopScorer(
            playerId: player.id!,
            playerName: player.name,
            teamId: team.id!,
            teamName: team.name,
            goals: entry.value,
          ),
        );
      }

      scorers.sort((a, b) {
        final goalsComparison = b.goals.compareTo(a.goals);

        if (goalsComparison != 0) return goalsComparison;

        final nameComparison = a.playerName.compareTo(b.playerName);

        if (nameComparison != 0) return nameComparison;

        return a.teamName.compareTo(b.teamName);
      });

      _topScorers = scorers;
    } catch (e) {
      debugPrint('Failed to load: $e');
      _error = AppError.loadFailed;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
