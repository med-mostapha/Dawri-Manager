import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';

/// The exact schema shipped in database version 1 (before knockout support).
const _v1Schema = [
  '''
  CREATE TABLE tournaments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    match_type TEXT NOT NULL DEFAULT 'homeAndAway'
    CHECK (match_type IN ('singleRound', 'homeAndAway'))
  )''',
  '''
  CREATE TABLE teams (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tournament_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    FOREIGN KEY (tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
    UNIQUE (tournament_id, name)
  )''',
  '''
  CREATE TABLE players (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    team_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    age INTEGER,
    FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE
  )''',
  '''
  CREATE TABLE matches (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tournament_id INTEGER NOT NULL,
    home_team_id INTEGER NOT NULL,
    away_team_id INTEGER NOT NULL,
    round_number INTEGER NOT NULL,
    scheduled_at TEXT,
    status TEXT NOT NULL DEFAULT 'scheduled',
    FOREIGN KEY (tournament_id) REFERENCES tournaments(id) ON DELETE CASCADE,
    FOREIGN KEY (home_team_id) REFERENCES teams(id) ON DELETE RESTRICT,
    FOREIGN KEY (away_team_id) REFERENCES teams(id) ON DELETE RESTRICT,
    CHECK (home_team_id != away_team_id),
    CHECK (round_number > 0),
    CHECK (status IN ('scheduled', 'finished'))
  )''',
  '''
  CREATE TABLE goals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    match_id INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    team_id INTEGER NOT NULL,
    minute INTEGER,
    FOREIGN KEY (match_id) REFERENCES matches(id) ON DELETE CASCADE,
    FOREIGN KEY (player_id) REFERENCES players(id) ON DELETE RESTRICT,
    FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE RESTRICT,
    CHECK (minute IS NULL OR minute >= 0)
  )''',
  'CREATE INDEX idx_teams_tournament_id ON teams(tournament_id)',
  'CREATE INDEX idx_players_team_id ON players(team_id)',
  'CREATE INDEX idx_matches_tournament_round ON matches(tournament_id, round_number)',
  'CREATE INDEX idx_goals_match_id ON goals(match_id)',
  'CREATE INDEX idx_goals_player_id ON goals(player_id)',
];

void main() {
  late Directory tempDirectory;
  late String path;
  late DatabaseHelper databaseHelper;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp();
    path = join(tempDirectory.path, 'test.db');

    // Create a v1 database with some data in it, like an old install would have.
    final v1 = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON;'),
      onCreate: (db, _) async {
        for (final statement in _v1Schema) {
          await db.execute(statement);
        }
      },
    );
    final tournamentId = await v1.insert('tournaments', {
      'name': 'Old league',
      'created_at': '2026-01-01 10:00',
      'match_type': 'singleRound',
    });
    final teamA = await v1.insert('teams', {
      'tournament_id': tournamentId,
      'name': 'A',
    });
    final teamB = await v1.insert('teams', {
      'tournament_id': tournamentId,
      'name': 'B',
    });
    final player = await v1.insert('players', {'team_id': teamA, 'name': 'p'});
    final match = await v1.insert('matches', {
      'tournament_id': tournamentId,
      'home_team_id': teamA,
      'away_team_id': teamB,
      'round_number': 1,
    });
    await v1.insert('goals', {
      'match_id': match,
      'player_id': player,
      'team_id': teamA,
    });
    await v1.close();

    databaseHelper = DatabaseHelper.forTesting(path);
  });

  tearDown(() async {
    await databaseHelper.close();
    await tempDirectory.delete(recursive: true);
  });

  test('upgrading v1 -> v2 does not crash and uses the v2 schema', () async {
    final db = await databaseHelper.database;

    expect(await db.getVersion(), 2);

    final matchColumns = await db.rawQuery('PRAGMA table_info(matches)');
    expect(
      matchColumns.map((column) => column['name']),
      contains('winner_team_id'),
    );

    // Foreign keys must still be enforced after the upgrade.
    final foreignKeys = await db.rawQuery('PRAGMA foreign_keys');
    expect(foreignKeys.first.values.first, 1);
    expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
  });

  test('knockout tournaments can be created after the upgrade', () async {
    await databaseHelper.insertTournament(
      Tournament(
        name: 'Cup',
        createdAt: getNow(),
        matchType: MatchType.knockout,
      ),
    );

    final tournaments = await databaseHelper.getTournaments();
    expect(
      tournaments.where((t) => t.matchType == MatchType.knockout),
      hasLength(1),
    );
  });

  test('a league schedule can be generated after the upgrade', () async {
    await databaseHelper.insertTournament(
      Tournament(name: 'League', createdAt: getNow()),
    );
    final tournamentId = (await databaseHelper.getTournaments())
        .firstWhere((t) => t.name == 'League')
        .id!;

    await databaseHelper.insertTeam(
      Team(tournamentId: tournamentId, name: 'A'),
    );
    await databaseHelper.insertTeam(
      Team(tournamentId: tournamentId, name: 'B'),
    );
    final teamIds = (await databaseHelper.getTeamsByTournament(tournamentId))
        .map((team) => team.id!)
        .toList();

    await databaseHelper.insertMatches(
      ScheduleGenerator.generate(
        tournamentId: tournamentId,
        teamIds: teamIds,
        matchType: MatchType.homeAndAway,
      ),
    );

    expect(
      await databaseHelper.getMatchesByTournament(tournamentId),
      hasLength(2),
    );
  });

  test('a fresh install creates the v2 schema directly', () async {
    final freshPath = join(tempDirectory.path, 'fresh.db');
    final fresh = DatabaseHelper.forTesting(freshPath);

    final db = await fresh.database;
    expect(await db.getVersion(), 2);

    await fresh.insertTournament(
      Tournament(
        name: 'Cup',
        createdAt: getNow(),
        matchType: MatchType.knockout,
      ),
    );
    expect(await fresh.getTournaments(), hasLength(1));

    await fresh.close();
  });
}
