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
import 'package:tournament_organizer/viewmodels/top_scorers_view_model.dart';

void main() {
  late Directory tempDirectory;
  late DatabaseHelper db;
  late TopScorersViewModel viewModel;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp();
    db = DatabaseHelper.forTesting(join(tempDirectory.path, 'test.db'));
    viewModel = TopScorersViewModel(db);
  });

  tearDown(() async {
    viewModel.dispose();
    await db.close();
    await tempDirectory.delete(recursive: true);
  });

  test('counts only goals from finished matches, sorted by goals', () async {
    await db.insertTournament(
      Tournament(
        name: 'League',
        createdAt: getNow(),
        matchType: MatchType.homeAndAway,
      ),
    );
    final tournamentId = (await db.getTournaments()).single.id!;

    await db.insertTeam(Team(tournamentId: tournamentId, name: 'Lions'));
    await db.insertTeam(Team(tournamentId: tournamentId, name: 'Eagles'));
    final teams = await db.getTeamsByTournament(tournamentId);
    final lions = teams.firstWhere((t) => t.name == 'Lions');
    final eagles = teams.firstWhere((t) => t.name == 'Eagles');

    await db.insertPlayer(Player(teamId: lions.id!, name: 'Ali'));
    await db.insertPlayer(Player(teamId: eagles.id!, name: 'Omar'));
    final ali = (await db.getPlayersByTeamId(lions.id!)).single;
    final omar = (await db.getPlayersByTeamId(eagles.id!)).single;

    await db.insertMatches(
      ScheduleGenerator.generate(
        tournamentId: tournamentId,
        teamIds: [lions.id!, eagles.id!],
        matchType: MatchType.homeAndAway,
      ),
    );
    final matches = await db.getMatchesByTournament(tournamentId);
    final finished = matches[0];
    final stillPlaying = matches[1];

    Future<void> score(Match match, Player player) => db.insertGoal(
      Goal(matchId: match.id!, playerId: player.id!, teamId: player.teamId),
    );

    // Finished match: Ali 2, Omar 1.
    await score(finished, ali);
    await score(finished, ali);
    await score(finished, omar);
    await db.finishMatch(finished.id!);

    // Unfinished match: these must not count yet.
    await score(stillPlaying, omar);
    await score(stillPlaying, omar);

    await viewModel.loadTopScorers(tournamentId);

    expect(viewModel.error, isNull);
    expect(
      viewModel.topScorers.map(
        (s) => '${s.playerName}/${s.teamName}/${s.goals}',
      ),
      ['Ali/Lions/2', 'Omar/Eagles/1'],
    );
  });

  test('a tournament without goals has no top scorers', () async {
    await db.insertTournament(Tournament(name: 'Empty', createdAt: getNow()));
    final tournamentId = (await db.getTournaments()).single.id!;

    await viewModel.loadTopScorers(tournamentId);

    expect(viewModel.error, isNull);
    expect(viewModel.topScorers, isEmpty);
  });
}
