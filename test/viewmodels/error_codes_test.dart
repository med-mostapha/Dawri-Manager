import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/viewmodels/goal_view_model.dart';
import 'package:tournament_organizer/viewmodels/player_view_model.dart';
import 'package:tournament_organizer/viewmodels/team_view_model.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';

/// View models must report specific [AppError] codes (never raw exception
/// text), so the UI can show the right localized message.
void main() {
  late Directory tempDirectory;
  late DatabaseHelper db;
  late int tournamentId;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp();
    db = DatabaseHelper.forTesting(join(tempDirectory.path, 'test.db'));

    await db.insertTournament(
      Tournament(
        name: 'League',
        createdAt: getNow(),
        matchType: MatchType.singleRound,
      ),
    );
    tournamentId = (await db.getTournaments()).single.id!;
  });

  tearDown(() async {
    await db.close();
    await tempDirectory.delete(recursive: true);
  });

  Future<List<Team>> addTeams(List<String> names) async {
    for (final name in names) {
      await db.insertTeam(Team(tournamentId: tournamentId, name: name));
    }
    return db.getTeamsByTournament(tournamentId);
  }

  group('TeamViewModel', () {
    late TeamViewModel viewModel;

    setUp(() => viewModel = TeamViewModel(db));
    tearDown(() => viewModel.dispose());

    test('a duplicate name reports duplicateTeamName', () async {
      await addTeams(['Lions']);

      final added = await viewModel.addTeam(
        Team(tournamentId: tournamentId, name: 'Lions'),
      );

      expect(added, isFalse);
      expect(viewModel.actionError, AppError.duplicateTeamName);
      // An action error must not replace the team list with an error screen.
      expect(viewModel.error, isNull);
    });

    test('renaming to an existing name reports duplicateTeamName', () async {
      final teams = await addTeams(['Lions', 'Eagles']);
      final eagles = teams.firstWhere((team) => team.name == 'Eagles');

      final updated = await viewModel.updateTeam(
        Team(id: eagles.id, tournamentId: tournamentId, name: 'Lions'),
      );

      expect(updated, isFalse);
      expect(viewModel.actionError, AppError.duplicateTeamName);
    });

    test('adding a team after the schedule reports teamsLocked, '
        'not duplicateTeamName', () async {
      await addTeams(['Lions', 'Eagles']);
      final tournament = (await db.getTournaments()).single;
      await TournamentViewModel(db).generateSchedule(tournament);

      final added = await viewModel.addTeam(
        Team(tournamentId: tournamentId, name: 'Tigers'),
      );

      expect(added, isFalse);
      expect(viewModel.actionError, AppError.teamsLocked);
      expect(await db.getTeamsByTournament(tournamentId), hasLength(2));
    });

    test('a successful add clears the previous action error', () async {
      await addTeams(['Lions']);
      await viewModel.addTeam(Team(tournamentId: tournamentId, name: 'Lions'));
      expect(viewModel.actionError, isNotNull);

      final added = await viewModel.addTeam(
        Team(tournamentId: tournamentId, name: 'Eagles'),
      );

      expect(added, isTrue);
      expect(viewModel.actionError, isNull);
    });
  });

  group('PlayerViewModel and GoalViewModel', () {
    late Team lions;
    late Team eagles;
    late Player scorer;
    late int matchId;

    setUp(() async {
      final teams = await addTeams(['Lions', 'Eagles']);
      lions = teams.firstWhere((t) => t.name == 'Lions');
      eagles = teams.firstWhere((t) => t.name == 'Eagles');

      await db.insertPlayer(Player(teamId: lions.id!, name: 'Scorer'));
      scorer = (await db.getPlayersByTeamId(lions.id!)).single;

      final tournament = (await db.getTournaments()).single;
      await TournamentViewModel(db).generateSchedule(tournament);
      matchId = (await db.getMatchesByTournament(tournamentId)).single.id!;
    });

    test('deleting a player with goals reports playerHasGoals', () async {
      await db.insertGoal(
        Goal(matchId: matchId, playerId: scorer.id!, teamId: lions.id!),
      );
      final viewModel = PlayerViewModel(db);

      final deleted = await viewModel.deletePlayer(scorer);

      expect(deleted, isFalse);
      expect(viewModel.actionError, AppError.playerHasGoals);
      expect(await db.getPlayerById(scorer.id!), isNotNull);
      viewModel.dispose();
    });

    test('deleting a player without goals succeeds', () async {
      final viewModel = PlayerViewModel(db);

      expect(await viewModel.deletePlayer(scorer), isTrue);
      expect(viewModel.actionError, isNull);
      expect(await db.getPlayerById(scorer.id!), isNull);
      viewModel.dispose();
    });

    test('adding a goal to a finished match reports '
        'matchFinishedReopenFirst', () async {
      await db.finishMatch(matchId);
      final viewModel = GoalViewModel(db);

      final added = await viewModel.addGoal(
        Goal(matchId: matchId, playerId: scorer.id!, teamId: lions.id!),
      );

      expect(added, isFalse);
      expect(viewModel.error, AppError.matchFinishedReopenFirst);
      viewModel.dispose();
    });

    test('a goal credited to the wrong team reports playerNotInTeam', () async {
      final viewModel = GoalViewModel(db);

      // Scorer plays for Lions, but the goal is credited to Eagles.
      final added = await viewModel.addGoal(
        Goal(matchId: matchId, playerId: scorer.id!, teamId: eagles.id!),
      );

      expect(added, isFalse);
      expect(viewModel.error, AppError.playerNotInTeam);
      viewModel.dispose();
    });
  });
}
