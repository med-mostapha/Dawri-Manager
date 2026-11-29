import 'package:flutter_test/flutter_test.dart';

import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/utils/search_filter.dart';

void main() {
  final teams = [
    Team(id: 1, tournamentId: 1, name: 'أحمد FC'),
    Team(id: 2, tournamentId: 1, name: 'Real Nouakchott'),
    Team(id: 3, tournamentId: 1, name: 'النجمة'),
    Team(id: 4, tournamentId: 1, name: 'Stars'),
  ];
  final counts = {1: 11, 2: 15, 3: 8, 4: 11};
  int count(Team t) => counts[t.id]!;
  List<int?> ids(List<Team> list) => [for (final t in list) t.id];

  test('empty query keeps every team in the added order', () {
    expect(ids(filterTeams(teams, query: '  ', playerCount: count)), [
      1,
      2,
      3,
      4,
    ]);
  });

  test('matches part of the name, ignoring case and spaces', () {
    expect(ids(filterTeams(teams, query: ' NOUAK ', playerCount: count)), [2]);
  });

  test('folds Arabic letter variants (أ = ا, ة = ه)', () {
    expect(ids(filterTeams(teams, query: 'احمد', playerCount: count)), [1]);
    expect(ids(filterTeams(teams, query: 'النجمه', playerCount: count)), [3]);
  });

  test('sorts by player count both ways, ties keep the added order', () {
    expect(
      ids(filterTeams(teams, sort: TeamSort.mostPlayers, playerCount: count)),
      [2, 1, 4, 3],
    );
    expect(
      ids(filterTeams(teams, sort: TeamSort.fewestPlayers, playerCount: count)),
      [3, 1, 4, 2],
    );
  });

  test('never changes the list it is given', () {
    final copy = [...teams];
    filterTeams(teams, sort: TeamSort.mostPlayers, playerCount: count);
    expect(teams, copy);
  });

  group('players', () {
    final players = [
      Player(id: 1, teamId: 1, name: 'Ahmed'),
      Player(id: 2, teamId: 1, name: 'Khalid'),
      Player(id: 3, teamId: 1, name: 'مُحمّد إبراهيم'),
    ];
    List<int?> pIds(List<Player> list) => [for (final p in list) p.id];

    test('empty query keeps every player', () {
      expect(pIds(filterPlayers(players)), [1, 2, 3]);
    });

    test('matches by name, ignoring case', () {
      expect(pIds(filterPlayers(players, query: 'KHA')), [2]);
    });

    test('ignores Arabic diacritics and alef variants', () {
      expect(pIds(filterPlayers(players, query: 'محمد ابراهيم')), [3]);
    });
  });

  test('matchesSearch', () {
    expect(matchesSearch('Real FC', ''), isTrue);
    expect(matchesSearch('Real FC', 'real'), isTrue);
    expect(matchesSearch('Real FC', 'city'), isFalse);
  });
}
