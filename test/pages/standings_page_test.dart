import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/team_standing.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/standings_page.dart';
import 'package:tournament_organizer/viewmodels/standings_view_model.dart';

/// Serves fixed standings so the page can be tested without a database.
class _FakeStandingsViewModel extends StandingsViewModel {
  _FakeStandingsViewModel(this._fixed)
    : super(DatabaseHelper.forTesting('unused.db'));

  final List<TeamStanding> _fixed;

  @override
  List<TeamStanding> get standings => _fixed;

  @override
  bool get isLoading => false;

  @override
  AppError? get error => null;

  @override
  Future<void> loadStandings(int tournamentId) async {}
}

const _lions = TeamStanding(
  teamId: 1,
  teamName: 'Lions',
  played: 1,
  won: 1,
  drawn: 0,
  lost: 0,
  goalsFor: 2,
  goalsAgainst: 0,
  points: 3,
);

const _eagles = TeamStanding(
  teamId: 2,
  teamName: 'Eagles',
  played: 1,
  won: 0,
  drawn: 0,
  lost: 1,
  goalsFor: 0,
  goalsAgainst: 2,
  points: 0,
);

Future<void> _pumpStandings(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<StandingsViewModel>.value(
      value: _FakeStandingsViewModel(const [_lions, _eagles]),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: Scaffold(
          body: StandingsPage(
            tournament: Tournament(id: 1, name: 'League', createdAt: 'now'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('standings with a finished match render without layout errors '
        '(${locale.languageCode})', (tester) async {
      await _pumpStandings(tester, locale);

      // A nested Expanded throws "Incorrect use of ParentDataWidget".
      expect(tester.takeException(), isNull);

      // Leader appears in the summary card and in the table.
      expect(find.text('Lions'), findsNWidgets(2));
      expect(find.text('Eagles'), findsOneWidget);
    });
  }
}
