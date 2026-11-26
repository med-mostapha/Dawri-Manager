import 'package:flutter/foundation.dart';
import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';

class TournamentViewModel extends ChangeNotifier {
  final DatabaseHelper _databaseHelper;

  TournamentViewModel(this._databaseHelper);

  List<Tournament> _tournaments = [];

  bool _isLoading = false;
  AppError? _error;

  List<Tournament> get tournaments => List.unmodifiable(_tournaments);
  bool get isLoading => _isLoading;
  AppError? get error => _error;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _refreshTournaments() async {
    _tournaments = await _databaseHelper.getTournaments();
  }

  Future<void> loadTournaments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _refreshTournaments();
    } catch (e, stackTrace) {
      debugPrint('Failed to load tournaments: $e');
      debugPrintStack(stackTrace: stackTrace);
      _error = AppError.loadFailed;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTournament(Tournament t) async {
    _error = null;

    try {
      await _databaseHelper.insertTournament(t);
      await _refreshTournaments();
      return true;
    } catch (e, stackTrace) {
      debugPrint("Can't add tournament: $e");
      debugPrintStack(stackTrace: stackTrace);
      _error = AppError.saveFailed;
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> updateTournament(
    Tournament t, {
    MatchType? originalMatchType,
  }) async {
    _error = null;

    try {
      if (t.id == null) {
        _error = AppError.unexpected;
        return false;
      }

      if (originalMatchType != null && originalMatchType != t.matchType) {
        final hasMatches = await _databaseHelper.hasMatchesForTournament(t.id!);

        if (hasMatches) {
          _error = AppError.formatLockedAfterSchedule;
          return false;
        }
      }

      await _databaseHelper.updateTournament(t);
      await _refreshTournaments();
      return true;
    } catch (e) {
      debugPrint('TournamentViewModel: $e');
      _error = AppError.saveFailed;
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> confirmKnockoutDraw(
    Tournament tournament,
    List<Match> matches,
  ) async {
    _error = null;

    if (tournament.id == null || tournament.matchType != MatchType.knockout) {
      _error = AppError.unexpected;
      notifyListeners();
      return false;
    }

    try {
      final existingMatches = await _databaseHelper.getMatchesByTournament(
        tournament.id!,
      );

      if (existingMatches.isNotEmpty) {
        _error = AppError.drawAlreadyConfirmed;
        return false;
      }

      final teams = await _databaseHelper.getTeamsByTournament(tournament.id!);
      final currentTeamIds = teams.map((team) => team.id!).toSet();

      final drawnTeamIds = <int>{};

      for (final match in matches) {
        if (match.tournamentId != tournament.id ||
            match.roundNumber != 1 ||
            match.homeTeamId == match.awayTeamId) {
          _error = AppError.invalidKnockoutDraw;
          return false;
        }

        drawnTeamIds.add(match.homeTeamId);
        drawnTeamIds.add(match.awayTeamId);
      }

      if (matches.length != teams.length ~/ 2 ||
          drawnTeamIds.length != teams.length ||
          !drawnTeamIds.containsAll(currentTeamIds)) {
        _error = AppError.invalidKnockoutDraw;
        return false;
      }

      await _databaseHelper.insertMatches(matches);

      return true;
    } catch (e) {
      debugPrint('TournamentViewModel: $e');
      _error = AppError.saveFailed;
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<List<Match>?> generateKnockoutDraw(Tournament tournament) async {
    _error = null;

    if (tournament.id == null) {
      _error = AppError.unexpected;
      notifyListeners();
      return null;
    }

    if (tournament.matchType != MatchType.knockout) {
      _error = AppError.unexpected;
      notifyListeners();
      return null;
    }

    try {
      final existingMatches = await _databaseHelper.getMatchesByTournament(
        tournament.id!,
      );

      if (existingMatches.isNotEmpty) {
        _error = AppError.drawAlreadyConfirmed;
        return null;
      }

      final teams = await _databaseHelper.getTeamsByTournament(tournament.id!);

      if (teams.length < 2 || (teams.length & (teams.length - 1)) != 0) {
        _error = AppError.teamCountNotPowerOfTwo;
        return null;
      }

      return ScheduleGenerator.generateKnockoutDraw(
        tournamentId: tournament.id!,
        teamIds: teams.map((team) => team.id!).toList(),
      );
    } catch (e) {
      debugPrint('TournamentViewModel: $e');
      _error = AppError.unexpected;
      return null;
    } finally {
      notifyListeners();
    }
  }

  Future<List<Match>?> generateNextKnockoutRound(
    Tournament tournament,
    int currentRound,
  ) async {
    _error = null;

    if (tournament.id == null || tournament.matchType != MatchType.knockout) {
      _error = AppError.unexpected;
      notifyListeners();
      return null;
    }

    try {
      final allMatches = await _databaseHelper.getMatchesByTournament(
        tournament.id!,
      );

      final currentMatches = await _databaseHelper.getMatchesByRound(
        tournament.id!,
        currentRound,
      );

      if (currentMatches.isEmpty) {
        _error = AppError.roundNotFinished;
        return null;
      }

      // Ensure all matches in the current round are finished.
      if (currentMatches.any((match) => match.status != MatchStatus.finished)) {
        _error = AppError.roundNotFinished;
        return null;
      }

      // Ensure every finished match has a valid winner.
      final winners = <int>[];

      for (final match in currentMatches) {
        final winnerId = match.winnerTeamId;

        if (winnerId == null ||
            (winnerId != match.homeTeamId && winnerId != match.awayTeamId)) {
          _error = AppError.winnerMissing;
          return null;
        }

        winners.add(winnerId);
      }

      // Check whether the next round already exists.
      if (allMatches.any((match) => match.roundNumber > currentRound)) {
        _error = AppError.nextRoundExists;
        return null;
      }

      // The tournament is complete when only one winner remains.
      if (winners.length == 1) {
        return [];
      }

      if (winners.length < 2 || winners.length.isOdd) {
        _error = AppError.unexpected;
        return null;
      }

      // Prepare the next round without saving it to the database.
      final nextRound = currentRound + 1;
      final nextMatches = <Match>[];

      for (int i = 0; i < winners.length; i += 2) {
        nextMatches.add(
          Match(
            tournamentId: tournament.id!,
            homeTeamId: winners[i],
            awayTeamId: winners[i + 1],
            roundNumber: nextRound,
          ),
        );
      }

      return nextMatches;
    } catch (e, stackTrace) {
      debugPrint('Failed to generate next knockout round: $e');
      debugPrintStack(stackTrace: stackTrace);
      _error = AppError.unexpected;
      return null;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> confirmNextKnockoutRound(
    Tournament tournament,
    int currentRound,
    List<Match> nextMatches,
  ) async {
    _error = null;

    if (tournament.id == null || tournament.matchType != MatchType.knockout) {
      _error = AppError.unexpected;
      notifyListeners();
      return false;
    }

    try {
      final currentMatches = await _databaseHelper.getMatchesByRound(
        tournament.id!,
        currentRound,
      );

      if (currentMatches.isEmpty ||
          currentMatches.any((match) => match.status != MatchStatus.finished)) {
        _error = AppError.roundNotFinished;
        return false;
      }

      final winners = currentMatches
          .map((match) => match.winnerTeamId)
          .toList();

      if (winners.any((winner) => winner == null)) {
        _error = AppError.winnerMissing;
        return false;
      }

      final winnerIds = winners.cast<int>();

      if (winnerIds.length < 2 || winnerIds.length.isOdd) {
        _error = AppError.unexpected;
        return false;
      }

      // Validate the proposed next-round matches.
      final expectedMatchCount = winnerIds.length ~/ 2;

      if (nextMatches.length != expectedMatchCount) {
        _error = AppError.unexpected;
        return false;
      }

      for (int i = 0; i < nextMatches.length; i++) {
        final match = nextMatches[i];

        if (match.tournamentId != tournament.id ||
            match.roundNumber != currentRound + 1 ||
            match.homeTeamId != winnerIds[i * 2] ||
            match.awayTeamId != winnerIds[i * 2 + 1] ||
            match.status != MatchStatus.scheduled) {
          _error = AppError.unexpected;
          return false;
        }
      }

      // Prevent duplicate round creation.
      final existingMatches = await _databaseHelper.getMatchesByTournament(
        tournament.id!,
      );

      if (existingMatches.any((match) => match.roundNumber > currentRound)) {
        _error = AppError.nextRoundExists;
        return false;
      }

      await _databaseHelper.insertMatches(nextMatches);

      return true;
    } catch (e, stackTrace) {
      debugPrint('Failed to confirm next knockout round: $e');
      debugPrintStack(stackTrace: stackTrace);
      _error = AppError.saveFailed;
      return false;
    } finally {
      notifyListeners();
    }
  }

  /// Returns the round whose winners still need a next round, or `null`.
  ///
  /// A round is ready when it is the latest round, all of its matches are
  /// finished, and it has more than one winner (one winner = the final).
  /// This lets the UI offer "Create next round" at any time, so a cancelled
  /// confirmation dialog can never leave the tournament stuck.
  Future<int?> findRoundReadyToAdvance(Tournament tournament) async {
    final latestRound = await _latestFinishedKnockoutRound(tournament);

    if (latestRound == null || latestRound.length < 2) return null;

    return latestRound.first.roundNumber;
  }

  /// Returns the champion's team ID once the final is finished, or `null`.
  Future<int?> findChampion(Tournament tournament) async {
    final latestRound = await _latestFinishedKnockoutRound(tournament);

    if (latestRound == null || latestRound.length != 1) return null;

    return latestRound.single.winnerTeamId;
  }

  /// The matches of the latest knockout round, if they are all finished
  /// with a winner. `null` for other formats or a round still in progress.
  Future<List<Match>?> _latestFinishedKnockoutRound(
    Tournament tournament,
  ) async {
    if (tournament.id == null || tournament.matchType != MatchType.knockout) {
      return null;
    }

    final matches = await _databaseHelper.getMatchesByTournament(
      tournament.id!,
    );

    if (matches.isEmpty) return null;

    final latestRoundNumber = matches
        .map((match) => match.roundNumber)
        .reduce((a, b) => a > b ? a : b);

    final latestRound = matches
        .where((match) => match.roundNumber == latestRoundNumber)
        .toList();

    final isComplete = latestRound.every(
      (match) =>
          match.status == MatchStatus.finished && match.winnerTeamId != null,
    );

    return isComplete ? latestRound : null;
  }

  Future<bool> generateSchedule(Tournament tournament) async {
    _error = null;

    if (tournament.matchType == MatchType.knockout) {
      _error = AppError.unexpected;
      notifyListeners();
      return false;
    }

    if (tournament.id == null) {
      _error = AppError.unexpected;
      notifyListeners();
      return false;
    }

    try {
      final existingMatches = await _databaseHelper.getMatchesByTournament(
        tournament.id!,
      );

      if (existingMatches.isNotEmpty) {
        _error = AppError.scheduleAlreadyGenerated;
        return false;
      }

      final teams = await _databaseHelper.getTeamsByTournament(tournament.id!);

      if (teams.length < 2) {
        _error = AppError.notEnoughTeams;
        return false;
      }

      final matches = ScheduleGenerator.generate(
        tournamentId: tournament.id!,
        teamIds: teams.map((team) => team.id!).toList(),
        matchType: tournament.matchType,
      );

      await _databaseHelper.insertMatches(matches);

      return true;
    } catch (e) {
      debugPrint('TournamentViewModel: $e');
      _error = AppError.saveFailed;
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<int> deleteTournament(int id) async {
    _error = null;

    try {
      final count = await _databaseHelper.deleteTournament(id);
      if (count > 0) {
        await _refreshTournaments();
      } else {
        _error = AppError.notFound;
      }
      return count;
    } catch (e) {
      debugPrint('TournamentViewModel: $e');
      _error = AppError.deleteFailed;
      return 0;
    } finally {
      notifyListeners();
    }
  }
}
