import 'package:flutter/foundation.dart';
import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';

class TeamViewModel extends ChangeNotifier {
  final DatabaseHelper _databaseHelper;

  TeamViewModel(this._databaseHelper);

  List<Team> _teams = [];
  Map<int, int> _playerCounts = {};
  bool _isLoading = false;
  AppError? _error;

  List<Team> get teams => List.unmodifiable(_teams);
  int playerCount(int teamId) => _playerCounts[teamId] ?? 0;

  bool get isLoading => _isLoading;

  /// Error from the last failed load. Shown in place of the team list.
  AppError? get error => _error;

  /// Error from the last failed add/update/delete. Shown in the dialog or
  /// a SnackBar, so it never replaces the team list.
  AppError? _actionError;
  AppError? get actionError => _actionError;

  Future<void> _refreshTeams(int tournamentId) async {
    _teams = await _databaseHelper.getTeamsByTournament(tournamentId);
  }

  int _loadRequestId = 0;

  Future<void> loadTeams(int tournamentId) async {
    final requestId = ++_loadRequestId;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final teams = await _databaseHelper.getTeamsByTournament(tournamentId);
      final playerCounts = await _databaseHelper.getPlayerCountsByTeam();

      if (requestId != _loadRequestId) return;

      _teams = teams;
      _playerCounts = playerCounts;
    } catch (e) {
      if (requestId != _loadRequestId) return;

      debugPrint('Failed to load teams: $e');
      _error = AppError.loadFailed;
    } finally {
      if (requestId == _loadRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> addTeam(Team team) async {
    _actionError = null;

    try {
      if (!await _ensureTeamsCanBeModified(team.tournamentId)) {
        return false;
      }

      await _databaseHelper.insertTeam(team);
      await _refreshTeams(team.tournamentId);
      return true;
    } catch (e) {
      debugPrint('Failed to add team: $e');
      _actionError = appErrorFrom(e, AppError.saveFailed);
      return false;
    } finally {
      notifyListeners();
    }
  }

  /// Renaming is allowed even after the schedule is generated.
  Future<bool> updateTeam(Team team) async {
    _actionError = null;

    try {
      await _databaseHelper.updateTeam(team);
      await _refreshTeams(team.tournamentId);
      return true;
    } catch (e) {
      debugPrint('Failed to update team: $e');
      _actionError = appErrorFrom(e, AppError.saveFailed);
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<int> deleteTeam(Team team) async {
    _actionError = null;

    if (team.id == null) {
      _actionError = AppError.unexpected;
      notifyListeners();
      return 0;
    }

    try {
      if (!await _ensureTeamsCanBeModified(team.tournamentId)) {
        return 0;
      }

      final count = await _databaseHelper.deleteTeam(team.id!);
      if (count > 0) {
        await _refreshTeams(team.tournamentId);
      } else {
        _actionError = AppError.notFound;
      }

      return count;
    } catch (e) {
      debugPrint('Failed to delete team: $e');
      _actionError = appErrorFrom(e, AppError.deleteFailed);
      return 0;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> canModifyTeams(int tournamentId) async {
    return !(await _databaseHelper.hasMatchesForTournament(tournamentId));
  }

  Future<bool> _ensureTeamsCanBeModified(int tournamentId) async {
    if (await canModifyTeams(tournamentId)) return true;

    _actionError = AppError.teamsLocked;
    return false;
  }
}
