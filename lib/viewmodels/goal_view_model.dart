import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/app_error.dart';
import '../models/goal.dart';
import '../utils/app_error_l10n.dart';

class GoalViewModel extends ChangeNotifier {
  final DatabaseHelper _databaseHelper;

  GoalViewModel(this._databaseHelper);

  List<Goal> _goals = [];
  Map<int, String> _playerNames = {};
  bool _isLoading = false;
  AppError? _error;

  List<Goal> get goals => List.unmodifiable(_goals);
  bool get isLoading => _isLoading;
  AppError? get error => _error;

  /// The scorer's name, loaded together with the goals. `null` if unknown.
  String? playerName(int playerId) => _playerNames[playerId];

  int getGoalsForTeam(int teamId) {
    return _goals.where((goal) => goal.teamId == teamId).length;
  }

  Future<void> loadGoals(int matchId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _databaseHelper.getGoalsByMatch(matchId),
        _databaseHelper.getScorerNamesByMatch(matchId),
      ]);
      _goals = results[0] as List<Goal>;
      _playerNames = results[1] as Map<int, String>;
    } catch (e) {
      debugPrint('Failed to load goals: $e');
      _error = AppError.loadFailed;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addGoal(Goal goal) =>
      _change(() => _databaseHelper.insertGoal(goal), goal.matchId);

  Future<bool> updateGoal(Goal goal) =>
      _change(() => _databaseHelper.updateGoal(goal), goal.matchId);

  Future<bool> deleteGoal(int goalId, int matchId) =>
      _change(() => _databaseHelper.deleteGoal(goalId), matchId);

  /// Runs a goal change and reloads the match's goals. Business-rule errors
  /// from the DB layer (finished match, wrong team) keep their own code; the
  /// raw exception text never reaches the UI.
  Future<bool> _change(Future<Object?> Function() action, int matchId) async {
    _error = null;

    try {
      await action();
      await loadGoals(matchId);
      return true;
    } catch (e) {
      debugPrint('Failed to change goal: $e');
      _error = appErrorFrom(e, AppError.saveFailed);
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
