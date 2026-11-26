import 'package:flutter/foundation.dart';
import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';

class PlayerViewModel extends ChangeNotifier {
  final DatabaseHelper _databaseHelper;

  PlayerViewModel(this._databaseHelper);

  List<Player> _players = [];
  bool _isLoading = false;
  AppError? _error;
  AppError? _actionError;

  List<Player> get players => List.unmodifiable(_players);

  bool get isLoading => _isLoading;

  /// Error from the last failed load. Shown in place of the player list.
  AppError? get error => _error;

  /// Error from the last failed add/update/delete. Shown in a dialog, so it
  /// never replaces the player list.
  AppError? get actionError => _actionError;

  void clearActionError() {
    _actionError = null;
    notifyListeners();
  }

  Future<void> _refreshPlayers(int teamId) async {
    _players = await _databaseHelper.getPlayersByTeamId(teamId);
  }

  Future<void> loadPlayers(int teamId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _refreshPlayers(teamId);
    } catch (e) {
      debugPrint('Failed to load players: $e');
      _error = AppError.loadFailed;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPlayer(Player player) async {
    _actionError = null;

    try {
      await _databaseHelper.insertPlayer(player);
      await _refreshPlayers(player.teamId);

      return true;
    } catch (e) {
      debugPrint('Failed to add player: $e');
      _actionError = appErrorFrom(e, AppError.saveFailed);
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> updatePlayer(Player player) async {
    _actionError = null;

    try {
      await _databaseHelper.updatePlayer(player);
      await _refreshPlayers(player.teamId);

      return true;
    } catch (e) {
      debugPrint('Failed to update player: $e');
      _actionError = appErrorFrom(e, AppError.saveFailed);
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> deletePlayer(Player player) async {
    _actionError = null;

    if (player.id == null) {
      _actionError = AppError.unexpected;
      notifyListeners();
      return false;
    }

    try {
      await _databaseHelper.deletePlayer(player.id!);
      await _refreshPlayers(player.teamId);

      return true;
    } catch (e) {
      debugPrint('Failed to delete player: $e');
      _actionError = appErrorFrom(e, AppError.deleteFailed);
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<Player?> getPlayerById(int playerId) async {
    try {
      return await _databaseHelper.getPlayerById(playerId);
    } catch (e) {
      debugPrint('Failed to load player $playerId: $e');
      return null;
    }
  }
}
