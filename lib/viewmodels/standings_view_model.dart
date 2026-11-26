import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/app_error.dart';
import '../models/team_standing.dart';
import '../utils/standings_calculator.dart';

class StandingsViewModel extends ChangeNotifier {
  final DatabaseHelper _databaseHelper;
  final StandingsCalculator _calculator;

  StandingsViewModel(this._databaseHelper, {StandingsCalculator? calculator})
    : _calculator = calculator ?? StandingsCalculator();

  List<TeamStanding> _standings = [];
  bool _isLoading = false;
  AppError? _error;

  List<TeamStanding> get standings => List.unmodifiable(_standings);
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
