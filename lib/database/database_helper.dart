import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/goal.dart';

class DatabaseHelper {
  /// The one shared connection, opened on first use. Caching the Future
  /// (not the Database) means concurrent first calls share a single open.
  Future<Database>? _db;
  static final DatabaseHelper instance = DatabaseHelper._constructor();
  String? _testDatabasePath;

  final String _tournamentsTableName = 'tournaments',
      _tournamentIdColumn = 'id',
      _tournamentNameColumn = 'name',
      _tournamentCreatedAtColumn = 'created_at',
      _tournamentMatchType = 'match_type';

  final String _teamsTableName = 'teams',
      _teamIdColumn = 'id',
      _teamNameColumn = 'name',
      _teamTournamentIdColumn = 'tournament_id';

  final String _playersTableName = 'players',
      _playerIdColumn = 'id',
      _playerNameColumn = 'name',
      _playerTeamIdColumn = 'team_id',
      _playerAgeColumn = 'age';

  final String _matchesTableName = 'matches',
      _matchIdColumn = 'id',
      _matchTournamentIdColumn = 'tournament_id',
      _matchHomeTeamIdColumn = 'home_team_id',
      _matchAwayTeamIdColumn = 'away_team_id',
      _matchRoundNumberColumn = 'round_number',
      _matchScheduledAtColumn = 'scheduled_at',
      _matchStatusColumn = 'status',
      _matchWinnerTeamIdColumn = 'winner_team_id';

  final String _goalsTableName = 'goals',
      _goalIdColumn = 'id',
      _goalMatchIdColumn = 'match_id',
      _goalPlayerIdColumn = 'player_id',
      _goalTeamIdColumn = 'team_id',
      _goalMinuteColumn = 'minute';

  DatabaseHelper._constructor();

  DatabaseHelper.forTesting(String path) {
    _testDatabasePath = path;
  }

  /// The shared connection. Always use this; never open the database
  /// yourself.
  Future<Database> get database {
    return _db ??= _openDatabase().catchError((Object error) {
      // Let the next call retry instead of caching the failure forever.
      _db = null;
      throw error;
    });
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    if (db != null) {
      await (await db).close();
    }
  }

  Future<Database> _openDatabase() async {
    final databaseDirPath = await getDatabasesPath();
    final databasePath =
        _testDatabasePath ?? join(databaseDirPath, 'tournament_organizer.db');

    final database = await openDatabase(
      databasePath,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: (db, version) => _createSchema(db),
      onUpgrade: _upgradeSchema,
    );

    return database;
  }

  /// Upgrades an existing database to [newVersion].
  ///
  /// v1 -> v2 (knockout support): v1 only ever ran on test devices, so its
  /// data is disposable and the tables are simply recreated.
  ///
  /// IMPORTANT: once the app has real users, every future version bump must
  /// migrate data instead (ALTER TABLE, or copy into a rebuilt table), and
  /// must come with a test in test/database_migration_test.dart.
  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      // Drop children before parents so no foreign key cascades or blocks.
      for (final table in [
        _goalsTableName,
        _matchesTableName,
        _playersTableName,
        _teamsTableName,
        _tournamentsTableName,
      ]) {
        await db.execute('DROP TABLE IF EXISTS $table');
      }
      await _createSchema(db);
    }
  }

  Future<void> _createSchema(DatabaseExecutor db) async {
    await db.execute('''
        CREATE TABLE $_tournamentsTableName (
          $_tournamentIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
          $_tournamentNameColumn TEXT NOT NULL,
          $_tournamentCreatedAtColumn TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          $_tournamentMatchType TEXT NOT NULL DEFAULT 'homeAndAway'
          CHECK ($_tournamentMatchType IN ('singleRound', 'homeAndAway', 'knockout'))
        );
      ''');

    await db.execute('''
        CREATE TABLE $_teamsTableName (
          $_teamIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
          $_teamTournamentIdColumn INTEGER NOT NULL,
          $_teamNameColumn TEXT NOT NULL,

          FOREIGN KEY ($_teamTournamentIdColumn)
          REFERENCES tournaments($_tournamentIdColumn)
          ON DELETE CASCADE,

          UNIQUE ($_teamTournamentIdColumn, $_teamNameColumn)
        );
      ''');

    await db.execute('''
        CREATE TABLE $_playersTableName (
          $_playerIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
          $_playerTeamIdColumn INTEGER NOT NULL,
          $_playerNameColumn TEXT NOT NULL,
          $_playerAgeColumn INTEGER,

          FOREIGN KEY ($_playerTeamIdColumn)
          REFERENCES teams($_teamIdColumn)
          ON DELETE CASCADE
        );
      ''');

    await db.execute('''
        CREATE TABLE $_matchesTableName (
          $_matchIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
          $_matchTournamentIdColumn INTEGER NOT NULL,
          $_matchHomeTeamIdColumn INTEGER NOT NULL,
          $_matchAwayTeamIdColumn INTEGER NOT NULL,
          $_matchWinnerTeamIdColumn INTEGER,
          $_matchRoundNumberColumn INTEGER NOT NULL,
          $_matchScheduledAtColumn TEXT,
          $_matchStatusColumn TEXT NOT NULL DEFAULT 'scheduled',

          FOREIGN KEY ($_matchTournamentIdColumn)
          REFERENCES tournaments($_tournamentIdColumn)
          ON DELETE CASCADE,

          FOREIGN KEY ($_matchWinnerTeamIdColumn)
          REFERENCES teams($_teamIdColumn)
          ON DELETE RESTRICT,

          FOREIGN KEY ($_matchHomeTeamIdColumn)
          REFERENCES teams($_teamIdColumn)
          ON DELETE RESTRICT,

          FOREIGN KEY ($_matchAwayTeamIdColumn)
          REFERENCES teams($_teamIdColumn)
          ON DELETE RESTRICT,

          CHECK ($_matchHomeTeamIdColumn != $_matchAwayTeamIdColumn),

          CHECK ($_matchRoundNumberColumn > 0),

          CHECK (
            $_matchStatusColumn IN ('scheduled', 'finished')
          ),

          CHECK (
            $_matchWinnerTeamIdColumn IS NULL OR
            $_matchWinnerTeamIdColumn IN (
            $_matchHomeTeamIdColumn,
            $_matchAwayTeamIdColumn
          )
        )
        );
      ''');

    await db.execute('''
        CREATE TABLE $_goalsTableName (
          $_goalIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
          $_goalMatchIdColumn INTEGER NOT NULL,
          $_goalPlayerIdColumn INTEGER NOT NULL,
          $_goalTeamIdColumn INTEGER NOT NULL,
          $_goalMinuteColumn INTEGER,

          FOREIGN KEY ($_goalMatchIdColumn)
          REFERENCES matches($_matchIdColumn)
          ON DELETE CASCADE,

          FOREIGN KEY ($_goalPlayerIdColumn)
          REFERENCES players($_playerIdColumn)
          ON DELETE RESTRICT,

          FOREIGN KEY ($_goalTeamIdColumn)
          REFERENCES teams($_teamIdColumn)
          ON DELETE RESTRICT,

          CHECK (
            $_goalMinuteColumn IS NULL OR $_goalMinuteColumn >= 0
          )
        );
      ''');

    await db.execute('''
        CREATE INDEX idx_teams_tournament_id
        ON $_teamsTableName($_teamTournamentIdColumn);
      ''');

    await db.execute('''
        CREATE INDEX idx_players_team_id
        ON $_playersTableName($_playerTeamIdColumn);
      ''');

    await db.execute('''
        CREATE INDEX idx_matches_tournament_round
        ON $_matchesTableName(
          $_matchTournamentIdColumn,
          $_matchRoundNumberColumn
        );
      ''');

    await db.execute('''
        CREATE INDEX idx_goals_match_id
        ON $_goalsTableName($_goalMatchIdColumn);
      ''');

    await db.execute('''
        CREATE INDEX idx_goals_player_id
        ON $_goalsTableName($_goalPlayerIdColumn);
      ''');
  }

  // Tournament CRUD
  Future<void> insertTournament(Tournament t) async {
    final db = await database;
    await db.insert(_tournamentsTableName, {
      _tournamentNameColumn: t.name,
      _tournamentCreatedAtColumn: t.createdAt,
      _tournamentMatchType: t.matchType.name,
    });
  }

  Future<List<Tournament>> getTournaments() async {
    final db = await database;
    final List data = await db.query(_tournamentsTableName);
    List<Tournament> tournament = data
        .map((v) => Tournament.fromMap(v))
        .toList();

    // ignore: avoid_print
    return tournament;
  }

  Future<Tournament?> getTournamentById(int tournamentId) async {
    final db = await database;

    final result = await db.query(
      _tournamentsTableName,
      where: '$_tournamentIdColumn = ?',
      whereArgs: [tournamentId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Tournament.fromMap(result.first);
  }

  Future<void> updateTournament(Tournament t) async {
    final db = await database;
    await db.update(
      _tournamentsTableName,
      {_tournamentNameColumn: t.name, _tournamentMatchType: t.matchType.name},
      where: '$_tournamentIdColumn = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> deleteTournament(int id) async {
    final db = await database;
    final count = await db.delete(
      _tournamentsTableName,
      where: '$_tournamentIdColumn = ?',
      whereArgs: [id],
    );
    return count;
  }

  // Team CRUD
  Future<void> insertTeam(Team team) async {
    final db = await database;
    await _rethrowDuplicateTeamName(
      () => db.insert(_teamsTableName, {
        _teamNameColumn: team.name,
        _teamTournamentIdColumn: team.tournamentId,
      }),
    );
  }

  /// Turns the UNIQUE(tournament_id, name) violation into a typed error.
  Future<void> _rethrowDuplicateTeamName(
    Future<Object?> Function() action,
  ) async {
    try {
      await action();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw AppException(AppError.duplicateTeamName, e.toString());
      }
      rethrow;
    }
  }

  // Future<List<Team>> getTeams() async {
  //   final db = await database;
  //   List data = await db.query(_teamsTableName);
  //   List<Team> teams = data.map((team) => Team.fromMap(team)).toList();
  //   return teams;
  // }

  Future<List<Team>> getTeamsByTournament(int tournamentId) async {
    final db = await database;
    final List<Map<String, Object?>> data = await db.query(
      _teamsTableName,
      where: '$_teamTournamentIdColumn = ?',
      whereArgs: [tournamentId],
    );

    return data.map((row) => Team.fromMap(row)).toList();
  }

  Future<void> updateTeam(Team team) async {
    final db = await database;
    await _rethrowDuplicateTeamName(
      () => db.update(
        _teamsTableName,
        {_teamNameColumn: team.name},
        where: '$_teamIdColumn = ?',
        whereArgs: [team.id],
      ),
    );
  }

  Future<int> deleteTeam(int id) async {
    final db = await database;
    final count = await db.delete(
      _teamsTableName,
      where: '$_teamIdColumn = ?',
      whereArgs: [id],
    );
    return count;
  }

  // Player CRUD
  Future<void> insertPlayer(Player p) async {
    final db = await database;
    await db.insert(_playersTableName, {
      _playerNameColumn: p.name,
      _playerAgeColumn: p.age,
      _playerTeamIdColumn: p.teamId,
    });
  }

  Future<Player?> getPlayerById(int playerId) async {
    final db = await database;

    final result = await db.query(
      _playersTableName,
      where: '$_playerIdColumn = ?',
      whereArgs: [playerId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Player.fromMap(result.first);
  }

  Future<Map<int, int>> getPlayerCountsByTeam() async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT $_playerTeamIdColumn, COUNT(*) AS player_count
    FROM $_playersTableName
    GROUP BY $_playerTeamIdColumn
  ''');

    return {
      for (final row in result)
        row[_playerTeamIdColumn] as int: row['player_count'] as int,
    };
  }

  Future<List<Player>> getPlayersByTeamId(int teamId) async {
    final db = await database;
    final List data = await db.query(
      _playersTableName,
      where: '$_playerTeamIdColumn = ?',
      whereArgs: [teamId],
    );
    List<Player> player = data.map((p) => Player.fromMap(p)).toList();
    return player;
  }

  /// All players of every team in a tournament, in one query.
  ///
  /// Use this instead of calling [getPlayersByTeamId] in a loop.
  Future<List<Player>> getPlayersByTournament(int tournamentId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT p.*
      FROM $_playersTableName p
      INNER JOIN $_teamsTableName t
        ON p.$_playerTeamIdColumn = t.$_teamIdColumn
      WHERE t.$_teamTournamentIdColumn = ?
      ORDER BY p.$_playerTeamIdColumn ASC, p.$_playerIdColumn ASC
      ''',
      [tournamentId],
    );

    return result.map((row) => Player.fromMap(row)).toList();
  }

  Future<void> updatePlayer(Player p) async {
    final db = await database;
    await db.update(
      _playersTableName,
      {_playerNameColumn: p.name, _playerAgeColumn: p.age},
      where: '$_playerIdColumn = ?',
      whereArgs: [p.id],
    );
  }

  Future<void> deletePlayer(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      final goals = await txn.query(
        _goalsTableName,
        columns: [_goalIdColumn],
        where: '$_goalPlayerIdColumn = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (goals.isNotEmpty) {
        throw const AppException(
          AppError.playerHasGoals,
          'Cannot delete a player who has recorded goals.',
        );
      }

      await txn.delete(
        _playersTableName,
        where: '$_playerIdColumn = ?',
        whereArgs: [id],
      );
    });
  }

  // Match CRUD

  Future<bool> hasMatchesForTournament(int tournamentId) async {
    final matches = await getMatchesByTournament(tournamentId);
    return matches.isNotEmpty;
  }

  Future<int> insertMatch(Match match) async {
    final db = await database;

    final matchData = match.toMap()..remove('id');

    return await db.insert(
      _matchesTableName,
      matchData,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<void> insertMatches(List<Match> matches) async {
    if (matches.isEmpty) {
      return;
    }

    final db = await database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (final match in matches) {
        batch.insert(_matchesTableName, match.toMap()..remove('id'));
      }

      await batch.commit(noResult: true);
    });
  }

  Future<List<Match>> getMatchesByTournament(int tournamentId) async {
    final db = await database;

    final result = await db.query(
      _matchesTableName,
      where: '$_matchTournamentIdColumn = ?',
      whereArgs: [tournamentId],
      orderBy: '$_matchRoundNumberColumn ASC, $_matchIdColumn ASC',
    );

    return result.map((row) => Match.fromMap(row)).toList();
  }

  Future<List<Match>> getMatchesByRound(
    int tournamentId,
    int roundNumber,
  ) async {
    final db = await database;

    final result = await db.query(
      _matchesTableName,
      where: '$_matchTournamentIdColumn = ? AND $_matchRoundNumberColumn = ?',
      whereArgs: [tournamentId, roundNumber],
      orderBy: '$_matchIdColumn ASC',
    );

    return result.map((row) => Match.fromMap(row)).toList();
  }

  Future<List<Match>> getLaterRoundMatches(
    int tournamentId,
    int roundNumber,
  ) async {
    final db = await database;

    final result = await db.query(
      _matchesTableName,
      where: '$_matchTournamentIdColumn = ? AND $_matchRoundNumberColumn > ?',
      whereArgs: [tournamentId, roundNumber],
      orderBy: '$_matchRoundNumberColumn ASC, $_matchIdColumn ASC',
    );

    return result.map((row) => Match.fromMap(row)).toList();
  }

  Future<int> updateMatch(Match match) async {
    if (match.id == null) {
      throw ArgumentError('Cannot update a match without an ID.');
    }

    final db = await database;

    final matchData = match.toMap()..remove('id');

    return await db.update(
      _matchesTableName,
      matchData,
      where: '$_matchIdColumn = ?',
      whereArgs: [match.id],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> deleteMatch(int matchId) async {
    final db = await database;

    return await db.transaction((txn) async {
      final goals = await txn.query(
        _goalsTableName,
        columns: [_goalIdColumn],
        where: '$_goalMatchIdColumn = ?',
        whereArgs: [matchId],
        limit: 1,
      );

      if (goals.isNotEmpty) {
        throw StateError('Cannot delete a match that has recorded goals.');
      }

      return await txn.delete(
        _matchesTableName,
        where: '$_matchIdColumn = ?',
        whereArgs: [matchId],
      );
    });
  }

  Future<int> reopenMatch(int matchId) async {
    final db = await database;

    return await db.transaction((txn) async {
      // Get the tournament and round of the match.

      final result = await txn.rawQuery(
        '''
  SELECT
    m.$_matchTournamentIdColumn,
    m.$_matchRoundNumberColumn,
    m.$_matchStatusColumn,
    t.$_tournamentMatchType
  FROM $_matchesTableName m
  INNER JOIN $_tournamentsTableName t
    ON m.$_matchTournamentIdColumn = t.$_tournamentIdColumn
  WHERE m.$_matchIdColumn = ?
  ''',
        [matchId],
      );

      if (result.isEmpty) {
        throw const AppException(AppError.notFound, 'Match not found.');
      }

      final match = result.first;

      if (match[_matchStatusColumn] != MatchStatus.finished.name) {
        throw const AppException(AppError.unexpected, 'Match is not finished.');
      }

      if (match[_tournamentMatchType] != MatchType.knockout.name) {
        return await txn.update(
          _matchesTableName,
          {
            _matchStatusColumn: MatchStatus.scheduled.name,
            _matchWinnerTeamIdColumn: null,
          },
          where: '$_matchIdColumn = ? AND $_matchStatusColumn = ?',
          whereArgs: [matchId, MatchStatus.finished.name],
        );
      }

      final tournamentId = match[_matchTournamentIdColumn] as int;
      final roundNumber = match[_matchRoundNumberColumn] as int;

      // Get all matches from later rounds.
      final laterMatches = await txn.query(
        _matchesTableName,
        columns: [_matchIdColumn, _matchStatusColumn],
        where: '$_matchTournamentIdColumn = ? AND $_matchRoundNumberColumn > ?',
        whereArgs: [tournamentId, roundNumber],
      );

      // Prevent reopening if any later match is finished.
      final hasFinishedLaterMatch = laterMatches.any(
        (match) => match[_matchStatusColumn] == MatchStatus.finished.name,
      );

      if (hasFinishedLaterMatch) {
        throw const AppException(
          AppError.laterRoundFinished,
          'Cannot reopen a match because a later round has finished.',
        );
      }

      // Delete goals belonging to scheduled matches in later rounds.
      for (final laterMatch in laterMatches) {
        final laterMatchId = laterMatch[_matchIdColumn] as int;

        await txn.delete(
          _goalsTableName,
          where: '$_goalMatchIdColumn = ?',
          whereArgs: [laterMatchId],
        );
      }

      // Delete all scheduled matches from later rounds.
      await txn.delete(
        _matchesTableName,
        where: '$_matchTournamentIdColumn = ? AND $_matchRoundNumberColumn > ?',
        whereArgs: [tournamentId, roundNumber],
      );

      // Reopen the selected match.
      return await txn.update(
        _matchesTableName,
        {
          _matchStatusColumn: MatchStatus.scheduled.name,
          _matchWinnerTeamIdColumn: null,
        },
        where: '$_matchIdColumn = ? AND $_matchStatusColumn = ?',
        whereArgs: [matchId, MatchStatus.finished.name],
      );
    });
  }

  Future<int> finishMatch(int matchId, {int? winnerTeamId}) async {
    final db = await database;

    return await db.transaction((txn) async {
      final result = await txn.rawQuery(
        '''
      SELECT
        m.$_matchHomeTeamIdColumn,
        m.$_matchAwayTeamIdColumn,
        m.$_matchStatusColumn,
        t.$_tournamentMatchType
      FROM $_matchesTableName m
      INNER JOIN $_tournamentsTableName t
        ON m.$_matchTournamentIdColumn = t.$_tournamentIdColumn
      WHERE m.$_matchIdColumn = ?
    ''',
        [matchId],
      );

      if (result.isEmpty) {
        throw const AppException(AppError.notFound, 'Match not found.');
      }

      final match = result.first;

      if (match[_matchStatusColumn] != MatchStatus.scheduled.name) {
        throw const AppException(
          AppError.unexpected,
          'Match is not scheduled.',
        );
      }

      final homeTeamId = match[_matchHomeTeamIdColumn] as int;
      final awayTeamId = match[_matchAwayTeamIdColumn] as int;
      final matchType = match[_tournamentMatchType] as String;

      if (matchType == MatchType.knockout.name && winnerTeamId == null) {
        throw const AppException(
          AppError.winnerMissing,
          'A winner must be selected for knockout matches.',
        );
      }

      if (winnerTeamId != null &&
          winnerTeamId != homeTeamId &&
          winnerTeamId != awayTeamId) {
        throw const AppException(
          AppError.unexpected,
          'Winner must be one of the participating teams.',
        );
      }

      return await txn.update(
        _matchesTableName,
        {
          _matchStatusColumn: MatchStatus.finished.name,
          _matchWinnerTeamIdColumn: winnerTeamId,
        },
        where: '$_matchIdColumn = ? AND $_matchStatusColumn = ?',
        whereArgs: [matchId, MatchStatus.scheduled.name],
      );
    });
  }

  // Goal CRUD
  Future<void> _validateGoal(Transaction txn, Goal goal) async {
    final matches = await txn.query(
      _matchesTableName,
      columns: [_matchHomeTeamIdColumn, _matchAwayTeamIdColumn],
      where: '$_matchIdColumn = ?',
      whereArgs: [goal.matchId],
      limit: 1,
    );

    if (matches.isEmpty) {
      throw const AppException(AppError.notFound, 'Match not found.');
    }

    final match = matches.first;
    final homeTeamId = match[_matchHomeTeamIdColumn] as int;
    final awayTeamId = match[_matchAwayTeamIdColumn] as int;

    if (goal.teamId != homeTeamId && goal.teamId != awayTeamId) {
      throw const AppException(
        AppError.unexpected,
        'The goal team is not part of this match.',
      );
    }

    final players = await txn.query(
      _playersTableName,
      columns: [_playerTeamIdColumn],
      where: '$_playerIdColumn = ?',
      whereArgs: [goal.playerId],
      limit: 1,
    );

    if (players.isEmpty) {
      throw const AppException(AppError.notFound, 'Player not found.');
    }

    final playerTeamId = players.first[_playerTeamIdColumn] as int;

    if (playerTeamId != goal.teamId) {
      throw const AppException(
        AppError.playerNotInTeam,
        'The selected player does not belong to the goal team.',
      );
    }
  }

  Future<void> _validateMatchIsEditable(Transaction txn, int matchId) async {
    final matches = await txn.query(
      _matchesTableName,
      columns: [_matchStatusColumn],
      where: '$_matchIdColumn = ?',
      whereArgs: [matchId],
      limit: 1,
    );

    if (matches.isEmpty) {
      throw const AppException(AppError.notFound, 'Match not found.');
    }

    final status = matches.first[_matchStatusColumn] as String;

    if (status != MatchStatus.scheduled.name) {
      throw const AppException(
        AppError.matchFinishedReopenFirst,
        'Cannot modify goals of a finished match. Reopen the match first.',
      );
    }
  }

  Future<int> insertGoal(Goal goal) async {
    final db = await database;

    return await db.transaction((txn) async {
      await _validateMatchIsEditable(txn, goal.matchId);
      await _validateGoal(txn, goal);

      final goalData = goal.toMap()..remove(_goalIdColumn);

      return await txn.insert(
        _goalsTableName,
        goalData,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    });
  }

  Future<List<Goal>> getGoalsByMatch(int matchId) async {
    final db = await database;

    final result = await db.query(
      _goalsTableName,
      where: '$_goalMatchIdColumn = ?',
      whereArgs: [matchId],
      orderBy: '$_goalMinuteColumn ASC, $_goalIdColumn ASC',
    );

    return result.map((row) => Goal.fromMap(row)).toList();
  }

  /// Names of the players who scored in a match, keyed by player ID.
  Future<Map<int, String>> getScorerNamesByMatch(int matchId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT DISTINCT p.$_playerIdColumn, p.$_playerNameColumn
      FROM $_goalsTableName g
      INNER JOIN $_playersTableName p
        ON g.$_goalPlayerIdColumn = p.$_playerIdColumn
      WHERE g.$_goalMatchIdColumn = ?
      ''',
      [matchId],
    );

    return {
      for (final row in result)
        row[_playerIdColumn] as int: row[_playerNameColumn] as String,
    };
  }

  /// All goals of every match in a tournament, in one query.
  ///
  /// Use this instead of calling [getGoalsByMatch] in a loop.
  Future<List<Goal>> getGoalsByTournament(int tournamentId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT g.*
      FROM $_goalsTableName g
      INNER JOIN $_matchesTableName m
        ON g.$_goalMatchIdColumn = m.$_matchIdColumn
      WHERE m.$_matchTournamentIdColumn = ?
      ORDER BY g.$_goalMatchIdColumn ASC,
        g.$_goalMinuteColumn ASC,
        g.$_goalIdColumn ASC
      ''',
      [tournamentId],
    );

    return result.map((row) => Goal.fromMap(row)).toList();
  }

  Future<int> updateGoal(Goal goal) async {
    if (goal.id == null) {
      throw ArgumentError('Cannot update a goal without an ID.');
    }

    final db = await database;

    return await db.transaction((txn) async {
      await _validateMatchIsEditable(txn, goal.matchId);
      await _validateGoal(txn, goal);

      final goalData = goal.toMap()..remove(_goalIdColumn);

      return await txn.update(
        _goalsTableName,
        goalData,
        where: '$_goalIdColumn = ?',
        whereArgs: [goal.id],
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    });
  }

  Future<int> deleteGoal(int goalId) async {
    final db = await database;

    return await db.transaction((txn) async {
      final goals = await txn.query(
        _goalsTableName,
        columns: [_goalMatchIdColumn],
        where: '$_goalIdColumn = ?',
        whereArgs: [goalId],
        limit: 1,
      );

      if (goals.isEmpty) {
        return 0;
      }

      final matchId = goals.first[_goalMatchIdColumn] as int;

      await _validateMatchIsEditable(txn, matchId);

      return await txn.delete(
        _goalsTableName,
        where: '$_goalIdColumn = ?',
        whereArgs: [goalId],
      );
    });
  }

  Future<int> deleteGoalsByMatch(int matchId) async {
    final db = await database;

    return await db.delete(
      _goalsTableName,
      where: '$_goalMatchIdColumn = ?',
      whereArgs: [matchId],
    );
  }
}
