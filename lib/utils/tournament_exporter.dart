import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:csv/csv.dart';

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class TournamentExportData {
  final Tournament tournament;
  final List<Team> teams;
  final List<Player> players;
  final List<Match> matches;
  final List<Goal> goals;

  TournamentExportData({
    required this.tournament,
    required this.teams,
    required this.players,
    required this.matches,
    required this.goals,
  });
}

class TournamentExporter {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<File> exportTournament(int tournamentId) async {
    final data = await fetchTournamentData(tournamentId);

    final csvFiles = await _runStage(
      'convert tournament data to CSV',
      () async => convertToCsv(data),
    );

    final zipFile = await createZipFile(csvFiles, data.tournament.name);

    return zipFile;
  }

  Future<TournamentExportData> fetchTournamentData(int tournamentId) async {
    // Fetch tournament
    final tournament = await _runStage(
      'fetch tournament',
      () => _databaseHelper.getTournamentById(tournamentId),
    );

    if (tournament == null) {
      throw Exception('Tournament $tournamentId was not found.');
    }

    // Fetch teams
    final teams = await _runStage(
      'fetch teams',
      () => _databaseHelper.getTeamsByTournament(tournamentId),
    );

    // Fetch players
    final List<Player> players = [];

    await _runStage('fetch players', () async {
      for (final team in teams) {
        final teamPlayers = await _databaseHelper.getPlayersByTeamId(team.id!);

        players.addAll(teamPlayers);
      }
    });

    // Fetch matches
    final matches = await _runStage(
      'fetch matches',
      () => _databaseHelper.getMatchesByTournament(tournamentId),
    );

    // Fetch goals
    final List<Goal> goals = [];

    await _runStage('fetch goals', () async {
      for (final match in matches) {
        final matchGoals = await _databaseHelper.getGoalsByMatch(match.id!);

        goals.addAll(matchGoals);
      }
    });

    return TournamentExportData(
      tournament: tournament,
      teams: teams,
      players: players,
      matches: matches,
      goals: goals,
    );
  }

  Map<String, String> convertToCsv(TournamentExportData data) {
    // Create lookup maps for related names.
    final teamNamesById = <int, String>{
      for (final team in data.teams)
        if (team.id != null) team.id!: team.name,
    };

    final playerNamesById = <int, String>{
      for (final player in data.players)
        if (player.id != null) player.id!: player.name,
    };

    return {
      'tournament.csv': _convertTable('tournament', [
        ['id', 'name', 'created_at', 'match_type'],
        [
          data.tournament.id,
          data.tournament.name,
          data.tournament.createdAt,
          data.tournament.matchType.name,
        ],
      ]),

      'teams.csv': _convertTable('teams', [
        ['id', 'tournament_id', 'name'],
        ...data.teams.map((team) => [team.id, team.tournamentId, team.name]),
      ]),

      'players.csv': _convertTable('players', [
        ['id', 'team_id', 'team_name', 'name', 'age'],
        ...data.players.map(
          (player) => [
            player.id,
            player.teamId,
            teamNamesById[player.teamId] ?? '',
            player.name,
            player.age ?? '',
          ],
        ),
      ]),

      'matches.csv': _convertTable('matches', [
        [
          'id',
          'tournament_id',
          'home_team_id',
          'home_team_name',
          'away_team_id',
          'away_team_name',
          'winner_team_id',
          'winner_team_name',
          'round_number',
          'scheduled_at',
          'status',
        ],
        ...data.matches.map(
          (match) => [
            match.id,
            match.tournamentId,
            match.homeTeamId,
            teamNamesById[match.homeTeamId] ?? '',
            match.awayTeamId,
            teamNamesById[match.awayTeamId] ?? '',
            match.winnerTeamId ?? '',
            match.winnerTeamId == null
                ? ''
                : teamNamesById[match.winnerTeamId] ?? '',
            match.roundNumber,
            match.scheduledAt?.toIso8601String() ?? '',
            match.status.name,
          ],
        ),
      ]),

      'goals.csv': _convertTable('goals', [
        [
          'id',
          'match_id',
          'player_id',
          'player_name',
          'team_id',
          'team_name',
          'minute',
        ],
        ...data.goals.map(
          (goal) => [
            goal.id,
            goal.matchId,
            goal.playerId,
            playerNamesById[goal.playerId] ?? '',
            goal.teamId,
            teamNamesById[goal.teamId] ?? '',
            goal.minute ?? '',
          ],
        ),
      ]),
    };
  }

  String _convertTable(String tableName, List<List<dynamic>> rows) {
    try {
      return csv.encode(rows);
    } catch (error) {
      throw Exception('Failed to convert $tableName data to CSV: $error');
    }
  }

  Future<File> createZipFile(
    Map<String, String> csvFiles,
    String tournamentName,
  ) async {
    final archive = await _runStage('create ZIP archive', () async {
      final archive = Archive();

      for (final entry in csvFiles.entries) {
        final csvBytes = utf8.encode('\uFEFF${entry.value}');

        archive.addFile(ArchiveFile(entry.key, csvBytes.length, csvBytes));
      }

      return archive;
    });

    final zipBytes = await _runStage('compress ZIP archive', () async {
      return ZipEncoder().encodeBytes(archive);
    });

    final zipFile = await _runStage('save ZIP file', () async {
      final directory = await getTemporaryDirectory();

      final safeName = tournamentName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

      final file = File(p.join(directory.path, '${safeName}_export.zip'));

      return file.writeAsBytes(zipBytes, flush: true);
    });

    return zipFile;
  }

  Future<T> _runStage<T>(String stage, Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw Exception('Tournament export failed during $stage: $error');
    }
  }
}
