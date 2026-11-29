import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/long_names.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/team_page.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';
import 'package:tournament_organizer/viewmodels/team_view_model.dart';
import 'package:tournament_organizer/widgets/entity_card.dart';

/// Serves a fixed number of teams so the page needs no database.
class _FakeTeamViewModel extends TeamViewModel {
  _FakeTeamViewModel(int count, {String prefix = 'Team', this.counts})
    : _fixed = [
        for (var i = 1; i <= count; i++)
          Team(id: i, tournamentId: 1, name: '$prefix $i'),
      ],
      super(DatabaseHelper.forTesting('unused.db'));

  final List<Team> _fixed;

  /// Players per team id; every team has 11 when null.
  final Map<int, int>? counts;

  @override
  List<Team> get teams => _fixed;

  @override
  bool get isLoading => false;

  @override
  AppError? get error => null;

  @override
  int playerCount(int teamId) => counts?[teamId] ?? 11;

  @override
  Future<void> loadTeams(int tournamentId) async {}
}

Future<void> _pumpTeams(
  WidgetTester tester, {
  required MatchType type,
  required int teamCount,
  String prefix = 'Team',
  Map<int, int>? counts,
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TeamViewModel>.value(
      value: _FakeTeamViewModel(teamCount, prefix: prefix, counts: counts),
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        locale: locale,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: TeamPage(
          tournament: Tournament(
            id: 1,
            name: 'Cup',
            createdAt: 'now',
            matchType: type,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _hint = find.byKey(const ValueKey('knockoutTeamCountHint'));

void main() {
  test('isValidKnockoutTeamCount accepts only powers of two from 2', () {
    final valid = [
      for (var n = 0; n <= 33; n++)
        if (ScheduleGenerator.isValidKnockoutTeamCount(n)) n,
    ];
    expect(valid, [2, 4, 8, 16, 32]);
  });

  testWidgets('knockout with 3 teams explains the rule', (tester) async {
    await _pumpTeams(tester, type: MatchType.knockout, teamCount: 3);

    expect(_hint, findsOneWidget);
    expect(
      find.text('Knockout needs 2, 4, 8, 16… teams (now 3).'),
      findsOneWidget,
    );
  });

  testWidgets('knockout with 4 teams says it is ready', (tester) async {
    await _pumpTeams(tester, type: MatchType.knockout, teamCount: 4);

    expect(find.text('4 teams: ready for the knockout draw.'), findsOneWidget);
  });

  testWidgets('league tournaments show no knockout hint', (tester) async {
    await _pumpTeams(tester, type: MatchType.homeAndAway, teamCount: 3);

    expect(_hint, findsNothing);
  });

  testWidgets('header shows the team count and the tournament name', (
    tester,
  ) async {
    await _pumpTeams(tester, type: MatchType.singleRound, teamCount: 6);

    expect(find.text('6 teams'), findsOneWidget);
    expect(find.text('Cup'), findsOneWidget);
    expect(find.text('Tap a team to see its players'), findsOneWidget);
  });

  testWidgets('each team card shows players and visible edit/delete', (
    tester,
  ) async {
    await _pumpTeams(tester, type: MatchType.singleRound, teamCount: 2);

    expect(find.text('11 players'), findsNWidgets(2));
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(2));

    final delete = tester.widget<Icon>(find.byIcon(Icons.delete_outline).first);
    expect(delete.color, AppTheme.light().colorScheme.error);
  });

  testWidgets('the edit icon opens the edit dialog (no long-press needed)', (
    tester,
  ) async {
    await _pumpTeams(tester, type: MatchType.singleRound, teamCount: 2);

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Edit Team'), findsWidgets);
  });

  testWidgets('Arabic + dark theme: plural header, no layout errors', (
    tester,
  ) async {
    await _pumpTeams(
      tester,
      type: MatchType.knockout,
      teamCount: 6,
      locale: const Locale('ar'),
      theme: AppTheme.dark(),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('6 فرق'), findsOneWidget);
    expect(find.text('11 لاعباً'), findsNWidgets(6));
  });

  testWidgets('a very long team name slides instead of being cut', (
    tester,
  ) async {
    await _pumpTeams(
      tester,
      type: MatchType.singleRound,
      teamCount: 1,
      prefix: longName,
    );

    expectNameNeverCut('$longName 1');
  });

  group('search and sort', () {
    final searchField = find.byKey(const ValueKey('teamSearchField'));
    final toggle = find.byKey(const ValueKey('teamSearchToggle'));

    List<String> shownTeams(WidgetTester tester) => [
      for (final card in tester.widgetList<EntityCard>(find.byType(EntityCard)))
        (card.key! as ValueKey<String>).value,
    ];

    testWidgets('is hidden until the search icon is tapped', (tester) async {
      await _pumpTeams(tester, type: MatchType.singleRound, teamCount: 3);

      expect(searchField, findsNothing);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(searchField, findsOneWidget);
    });

    testWidgets('the search bar takes the place of the knockout hint', (
      tester,
    ) async {
      await _pumpTeams(tester, type: MatchType.knockout, teamCount: 4);

      // 🔍 sits on the hint line.
      final hintY = tester.getCenter(_hint).dy;
      expect((tester.getCenter(toggle).dy - hintY).abs(), lessThan(4));

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(_hint, findsNothing);
      expect(searchField, findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(_hint, findsOneWidget);
      expect(searchField, findsNothing);
    });

    testWidgets('league tournaments also get the search line', (tester) async {
      await _pumpTeams(tester, type: MatchType.singleRound, teamCount: 3);

      expect(find.text('Search or sort teams'), findsOneWidget);
      expect(toggle, findsOneWidget);
    });

    testWidgets('filters by name and closing shows every team again', (
      tester,
    ) async {
      await _pumpTeams(tester, type: MatchType.singleRound, teamCount: 12);
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      await tester.enterText(searchField, 'team 1');
      await tester.pump();
      // "Team 1", "Team 10", "Team 11", "Team 12".
      expect(find.text('Team 1'), findsOneWidget);
      expect(find.text('Team 10'), findsOneWidget);
      expect(find.text('Team 2'), findsNothing);
      // The header still counts every team.
      expect(find.text('12 teams'), findsOneWidget);

      await tester.enterText(searchField, 'zzz');
      await tester.pump();
      expect(find.text('No team matches your search'), findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(searchField, findsNothing);
      expect(find.text('Team 2'), findsOneWidget);
    });

    testWidgets('sorts by player count both ways', (tester) async {
      await _pumpTeams(
        tester,
        type: MatchType.singleRound,
        teamCount: 3,
        counts: {1: 5, 2: 14, 3: 9},
      );
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      Future<void> pick(String label) async {
        await tester.tap(find.byKey(const ValueKey('teamSortButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      expect(shownTeams(tester), ['team-1', 'team-2', 'team-3']);
      await pick('Most players first');
      expect(shownTeams(tester), ['team-2', 'team-3', 'team-1']);
      await pick('Fewest players first');
      expect(shownTeams(tester), ['team-1', 'team-3', 'team-2']);
    });

    testWidgets('Arabic: opens without layout errors', (tester) async {
      await _pumpTeams(
        tester,
        type: MatchType.knockout,
        teamCount: 4,
        locale: const Locale('ar'),
      );
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('البحث عن فريق'), findsOneWidget);
    });
  });
}
