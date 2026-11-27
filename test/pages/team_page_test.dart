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

/// Serves a fixed number of teams so the page needs no database.
class _FakeTeamViewModel extends TeamViewModel {
  _FakeTeamViewModel(int count, {String prefix = 'Team'})
    : _fixed = [
        for (var i = 1; i <= count; i++)
          Team(id: i, tournamentId: 1, name: '$prefix $i'),
      ],
      super(DatabaseHelper.forTesting('unused.db'));

  final List<Team> _fixed;

  @override
  List<Team> get teams => _fixed;

  @override
  bool get isLoading => false;

  @override
  AppError? get error => null;

  @override
  int playerCount(int teamId) => 11;

  @override
  Future<void> loadTeams(int tournamentId) async {}
}

Future<void> _pumpTeams(
  WidgetTester tester, {
  required MatchType type,
  required int teamCount,
  String prefix = 'Team',
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TeamViewModel>.value(
      value: _FakeTeamViewModel(teamCount, prefix: prefix),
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
}
