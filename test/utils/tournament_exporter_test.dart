import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/tournament_exporter.dart';

/// Decodes a CSV file back into rows of strings.
List<List<String>> _rows(String csvText) => csv
    .decode(csvText)
    .map((row) => row.map((cell) => cell.toString()).toList())
    .toList();

void main() {
  // Names with commas, quotes and Arabic text are the cases that break
  // naive CSV writers.
  final data = TournamentExportData(
    tournament: Tournament(
      id: 7,
      name: 'دوري الأحياء, 2026',
      createdAt: '2026-11-26 10:00',
      matchType: MatchType.knockout,
    ),
    teams: [
      Team(id: 1, tournamentId: 7, name: 'الأسود'),
      Team(id: 2, tournamentId: 7, name: 'Eagles "FC"'),
    ],
    players: [
      Player(id: 10, teamId: 1, name: 'علي', age: 21),
      Player(id: 20, teamId: 2, name: 'Smith, John'),
    ],
    matches: [
      const Match(
        id: 100,
        tournamentId: 7,
        homeTeamId: 1,
        awayTeamId: 2,
        winnerTeamId: 1,
        roundNumber: 1,
        status: MatchStatus.finished,
      ),
      const Match(
        id: 101,
        tournamentId: 7,
        homeTeamId: 2,
        awayTeamId: 1,
        roundNumber: 2,
      ),
    ],
    goals: [
      const Goal(id: 1000, matchId: 100, playerId: 10, teamId: 1, minute: 45),
      const Goal(id: 1001, matchId: 100, playerId: 20, teamId: 2),
    ],
  );

  late Map<String, String> files;

  setUp(() {
    files = TournamentExporter().convertToCsv(data);
  });

  test('produces one CSV per table', () {
    expect(files.keys, {
      'tournament.csv',
      'teams.csv',
      'players.csv',
      'matches.csv',
      'goals.csv',
    });
  });

  test('tournament.csv keeps commas and Arabic text intact', () {
    expect(_rows(files['tournament.csv']!), [
      ['id', 'name', 'created_at', 'match_type'],
      ['7', 'دوري الأحياء, 2026', '2026-11-26 10:00', 'knockout'],
    ]);
  });

  test('teams.csv keeps quotes in names', () {
    expect(_rows(files['teams.csv']!), [
      ['id', 'tournament_id', 'name'],
      ['1', '7', 'الأسود'],
      ['2', '7', 'Eagles "FC"'],
    ]);
  });

  test('players.csv adds the team name and leaves unknown age empty', () {
    expect(_rows(files['players.csv']!), [
      ['id', 'team_id', 'team_name', 'name', 'age'],
      ['10', '1', 'الأسود', 'علي', '21'],
      ['20', '2', 'Eagles "FC"', 'Smith, John', ''],
    ]);
  });

  test('matches.csv names both teams and the winner, if any', () {
    final rows = _rows(files['matches.csv']!);

    expect(rows.first, [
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
    ]);
    expect(rows[1], [
      '100', '7', '1', 'الأسود', '2', 'Eagles "FC"', //
      '1', 'الأسود', '1', '', 'finished',
    ]);
    // No winner yet: both winner columns are empty.
    expect(rows[2], [
      '101', '7', '2', 'Eagles "FC"', '1', 'الأسود', //
      '', '', '2', '', 'scheduled',
    ]);
  });

  test('goals.csv names the scorer and team, empty minute when unknown', () {
    expect(_rows(files['goals.csv']!), [
      [
        'id',
        'match_id',
        'player_id',
        'player_name',
        'team_id',
        'team_name',
        'minute',
      ],
      ['1000', '100', '10', 'علي', '1', 'الأسود', '45'],
      ['1001', '100', '20', 'Smith, John', '2', 'Eagles "FC"', ''],
    ]);
  });
}
