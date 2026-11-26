import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';

/// getGoalsByTournament / getPlayersByTournament replace one-query-per-row
/// loops, so they must return exactly what the loops returned.
void main() {
  late Directory tempDirectory;
  late DatabaseHelper db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp();
    db = DatabaseHelper.forTesting(join(tempDirectory.path, 'test.db'));
  });

  tearDown(() async {
    await db.close();
    await tempDirectory.delete(recursive: true);
  });

  /// A home-and-away league with 3 teams, 2 players each, and one goal per
  /// match scored by a home player. Returns the tournament ID.
  Future<int> seedTournament(String name) async {
    await db.insertTournament(Tournament(name: name, createdAt: getNow()));
    final tournamentId = (await db.getTournaments())
        .firstWhere((t) => t.name == name)
        .id!;

    for (final teamName in ['A', 'B', 'C']) {
      await db.insertTeam(Team(tournamentId: tournamentId, name: teamName));
    }
    final teams = await db.getTeamsByTournament(tournamentId);

    for (final team in teams) {
      await db.insertPlayer(Player(teamId: team.id!, name: '${team.name}1'));
      await db.insertPlayer(Player(teamId: team.id!, name: '${team.name}2'));
    }

    await db.insertMatches(
      ScheduleGenerator.generate(
        tournamentId: tournamentId,
        teamIds: teams.map((t) => t.id!).toList(),
        matchType: MatchType.homeAndAway,
      ),
    );

    for (final match in await db.getMatchesByTournament(tournamentId)) {
      final scorer = (await db.getPlayersByTeamId(match.homeTeamId)).first;
      await db.insertGoal(
        Goal(
          matchId: match.id!,
          playerId: scorer.id!,
          teamId: match.homeTeamId,
          minute: 10,
        ),
      );
    }

    return tournamentId;
  }

  Future<List<int>> loopGoalIds(int tournamentId) async {
    final ids = <int>[];
    for (final match in await db.getMatchesByTournament(tournamentId)) {
      ids.addAll((await db.getGoalsByMatch(match.id!)).map((g) => g.id!));
    }
    return ids;
  }

  Future<List<int>> loopPlayerIds(int tournamentId) async {
    final ids = <int>[];
    for (final team in await db.getTeamsByTournament(tournamentId)) {
      ids.addAll((await db.getPlayersByTeamId(team.id!)).map((p) => p.id!));
    }
    return ids;
  }

  test('getGoalsByTournament returns the same goals as the per-match loop, '
      'and only for that tournament', () async {
    final first = await seedTournament('First');
    final second = await seedTournament('Second');

    for (final tournamentId in [first, second]) {
      final goals = await db.getGoalsByTournament(tournamentId);

      // 3 teams home-and-away = 6 matches, one goal each.
      expect(goals, hasLength(6));
      expect(
        goals.map((g) => g.id).toSet(),
        (await loopGoalIds(tournamentId)).toSet(),
      );

      final matchIds = (await db.getMatchesByTournament(tournamentId))
          .map((m) => m.id)
          .toSet();
      expect(goals.every((g) => matchIds.contains(g.matchId)), isTrue);
    }
  });

  test('getPlayersByTournament returns the same players as the per-team '
      'loop, and only for that tournament', () async {
    final first = await seedTournament('First');
    final second = await seedTournament('Second');

    for (final tournamentId in [first, second]) {
      final players = await db.getPlayersByTournament(tournamentId);

      expect(players, hasLength(6));
      expect(
        players.map((p) => p.id).toSet(),
        (await loopPlayerIds(tournamentId)).toSet(),
      );
    }
  });

  test('both return empty lists for a tournament without data', () async {
    await db.insertTournament(Tournament(name: 'Empty', createdAt: getNow()));
    final tournamentId = (await db.getTournaments()).single.id!;

    expect(await db.getGoalsByTournament(tournamentId), isEmpty);
    expect(await db.getPlayersByTournament(tournamentId), isEmpty);
  });
}
