import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/app_error.dart';
import '../models/match.dart';
import '../models/team_standing.dart';
import '../utils/standings_calculator.dart';

class StandingsViewModel extends ChangeNotifier {
  final DatabaseHelper _databaseHelper;
  final StandingsCalculator _calculator;

  StandingsViewModel(this._databaseHelper, {StandingsCalculator? calculator})
    : _calculator = calculator ?? StandingsCalculator();

  List<TeamStanding> _standings = [];
  int _lastPlayedRound = 0;
  bool _isLoading = false;
  AppError? _error;

  List<TeamStanding> get standings => List.unmodifiable(_standings);

  /// The highest round with a finished match (0 when none is finished).
  int get lastPlayedRound => _lastPlayedRound;
  bool get isLoading => _isLoading;
  AppError? get error => _error;

  Future<void> loadStandings(int tournamentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final teams = await _databaseHelper.getTeamsByTournament(tournamentId);

      final matches = await _databaseHelper.getMatchesByTournament(
        tournamentId,
      );

      // The calculator ignores goals of unfinished matches.
      final goals = await _databaseHelper.getGoalsByTournament(tournamentId);

      _lastPlayedRound = matches
          .where((match) => match.status == MatchStatus.finished)
          .fold(
            0,
            (last, match) =>
                match.roundNumber > last ? match.roundNumber : last,
          );

      _standings = _calculator.calculate(
        teams: teams,
        matches: matches,
        goals: goals,
      );
    } catch (e) {
      debugPrint('Failed to load: $e');
      _error = AppError.loadFailed;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
