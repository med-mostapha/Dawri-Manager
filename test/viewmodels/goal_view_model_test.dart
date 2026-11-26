import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';
import 'package:tournament_organizer/viewmodels/goal_view_model.dart';

void main() {
  late Directory tempDirectory;
  late DatabaseHelper db;
  late GoalViewModel viewModel;
  late Player ali;
  late Player omar;
  late List<Match> matches;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp();
    db = DatabaseHelper.forTesting(join(tempDirectory.path, 'test.db'));
    viewModel = GoalViewModel(db);

    await db.insertTournament(Tournament(name: 'League', createdAt: getNow()));
    final tournamentId = (await db.getTournaments()).single.id!;

    await db.insertTeam(Team(tournamentId: tournamentId, name: 'Lions'));
    await db.insertTeam(Team(tournamentId: tournamentId, name: 'Eagles'));
    final teams = await db.getTeamsByTournament(tournamentId);
    final lions = teams.firstWhere((t) => t.name == 'Lions');
    final eagles = teams.firstWhere((t) => t.name == 'Eagles');

    await db.insertPlayer(Player(teamId: lions.id!, name: 'Ali'));
    await db.insertPlayer(Player(teamId: eagles.id!, name: 'Omar'));
    ali = (await db.getPlayersByTeamId(lions.id!)).single;
    omar = (await db.getPlayersByTeamId(eagles.id!)).single;

    // Home-and-away: two matches between the same teams.
    await db.insertMatches(
      ScheduleGenerator.generate(
        tournamentId: tournamentId,
        teamIds: [lions.id!, eagles.id!],
        matchType: MatchType.homeAndAway,
      ),
    );
    matches = await db.getMatchesByTournament(tournamentId);
  });

  tearDown(() async {
    viewModel.dispose();
    await db.close();
    await tempDirectory.delete(recursive: true);
  });

  Goal goalBy(Player player, Match match) =>
      Goal(matchId: match.id!, playerId: player.id!, teamId: player.teamId);

  test('scorer names are available right after loading the goals', () async {
    await db.insertGoal(goalBy(ali, matches[0]));

    await viewModel.loadGoals(matches[0].id!);

    expect(viewModel.goals, hasLength(1));
    expect(viewModel.playerName(ali.id!), 'Ali');
  });

  test('adding a goal by a new scorer loads that name too', () async {
    await viewModel.loadGoals(matches[0].id!);
    expect(viewModel.playerName(omar.id!), isNull);

    expect(await viewModel.addGoal(goalBy(omar, matches[0])), isTrue);

    expect(viewModel.playerName(omar.id!), 'Omar');
  });

  test('names belong to the loaded match only', () async {
    await db.insertGoal(goalBy(ali, matches[0]));
    await db.insertGoal(goalBy(omar, matches[1]));

    await viewModel.loadGoals(matches[1].id!);

    expect(viewModel.playerName(omar.id!), 'Omar');
    expect(viewModel.playerName(ali.id!), isNull);
  });

  test('a renamed player shows the new name after reloading', () async {
    await db.insertGoal(goalBy(ali, matches[0]));
    await viewModel.loadGoals(matches[0].id!);

    await db.updatePlayer(
      Player(id: ali.id, teamId: ali.teamId, name: 'Ali B'),
    );
    await viewModel.loadGoals(matches[0].id!);

    expect(viewModel.playerName(ali.id!), 'Ali B');
  });
}
