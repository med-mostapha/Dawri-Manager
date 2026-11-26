import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/team_page.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';
import 'package:tournament_organizer/viewmodels/team_view_model.dart';

/// Serves a fixed number of teams so the page needs no database.
class _FakeTeamViewModel extends TeamViewModel {
  _FakeTeamViewModel(int count)
    : _fixed = [
        for (var i = 1; i <= count; i++)
          Team(id: i, tournamentId: 1, name: 'Team $i'),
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
  Future<void> loadTeams(int tournamentId) async {}
}

Future<void> _pumpTeams(
  WidgetTester tester, {
  required MatchType type,
  required int teamCount,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TeamViewModel>.value(
      value: _FakeTeamViewModel(teamCount),
      child: MaterialApp(
        locale: const Locale('en'),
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
}
