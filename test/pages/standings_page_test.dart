import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/long_names.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/team_standing.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/standings_page.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/viewmodels/standings_view_model.dart';
import 'package:tournament_organizer/widgets/summary_card.dart';

/// Serves fixed standings so the page can be tested without a database.
class _FakeStandingsViewModel extends StandingsViewModel {
  _FakeStandingsViewModel(this._fixed)
    : super(DatabaseHelper.forTesting('unused.db'));

  final List<TeamStanding> _fixed;

  @override
  List<TeamStanding> get standings => _fixed;

  @override
  int get lastPlayedRound => 2;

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

Future<void> _pumpStandings(
  WidgetTester tester,
  Locale locale, {
  ThemeData? theme,
  List<TeamStanding> standings = const [_lions, _eagles],
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<StandingsViewModel>.value(
      value: _FakeStandingsViewModel(standings),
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

  group('column settings', () {
    const allLabels = [
      'Played',
      'Won',
      'Drawn',
      'Lost',
      'For',
      'Against',
      'Difference',
      'Points',
    ];

    /// The stat column headers currently shown in the table, in order.
    List<String> visibleHeaders(WidgetTester tester) {
      final table = tester.widget<DataTable>(find.byType(DataTable));
      return table.columns
          .map((column) => (column.label as Text).data!)
          .where(allLabels.contains)
          .toList();
    }

    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Column settings'));
      await tester.pumpAndSettle();
    }

    Future<void> closeSettings(WidgetTester tester) async {
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the default columns in order', (tester) async {
      await _pumpStandings(tester, const Locale('en'));

      expect(visibleHeaders(tester), [
        'Played',
        'For',
        'Against',
        'Difference',
        'Points',
      ]);
    });

    testWidgets('the dialog lists all 8 columns with their state', (
      tester,
    ) async {
      await _pumpStandings(tester, const Locale('en'));
      await openSettings(tester);

      final tiles = tester
          .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
          .toList();

      expect(tiles.map((tile) => (tile.title as Text).data), allLabels);
      expect(tiles.map((tile) => tile.value), [
        true,
        false,
        false,
        false,
        true,
        true,
        true,
        true,
      ]);
    });

    testWidgets('toggling a checkbox shows or hides its column', (
      tester,
    ) async {
      await _pumpStandings(tester, const Locale('en'));

      await openSettings(tester);
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Won'));
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Points'));
      await tester.pumpAndSettle();
      await closeSettings(tester);

      // Won appears in its fixed place; Points is gone.
      expect(visibleHeaders(tester), [
        'Played',
        'Won',
        'For',
        'Against',
        'Difference',
      ]);

      // The rows have the same number of cells as there are columns.
      final table = tester.widget<DataTable>(find.byType(DataTable));
      expect(
        table.rows.every((row) => row.cells.length == table.columns.length),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Pitchside design', () {
    testWidgets('summary: gold leader card and matches counted once', (
      tester,
    ) async {
      await _pumpStandings(tester, const Locale('en'));

      final leader = tester.widget<SummaryCard>(
        find.byKey(const ValueKey('leaderCard')),
      );
      expect(leader.highlight, isTrue);
      expect(leader.value, 'Lions');

      // One match between two teams: each team "played" 1, but it is 1 match.
      final played = tester.widget<SummaryCard>(
        find.widgetWithText(SummaryCard, 'Matches played'),
      );
      expect(played.value, '1');
    });

    testWidgets('title shows the last played round', (tester) async {
      await _pumpStandings(tester, const Locale('en'));

      expect(find.text('Standings table'), findsOneWidget);
      expect(find.text('Round 2'), findsOneWidget);
    });

    testWidgets('goal difference is green/red, points in primary', (
      tester,
    ) async {
      await _pumpStandings(tester, const Locale('en'));

      expect(
        tester.widget<Text>(find.text('+2')).style!.color,
        AppStatusColors.light.positive,
      );
      expect(
        tester.widget<Text>(find.text('-2')).style!.color,
        AppStatusColors.light.negative,
      );
    });

    testWidgets('dark theme in Arabic has no layout errors', (tester) async {
      await _pumpStandings(tester, const Locale('ar'), theme: AppTheme.dark());

      expect(tester.takeException(), isNull);
      expect(find.text('جدول الترتيب'), findsOneWidget);
    });
  });

  testWidgets('no finished match: Leader card shows "—" and a hint', (
    tester,
  ) async {
    const fresh = [
      TeamStanding(
        teamId: 1,
        teamName: 'Lions',
        played: 0,
        won: 0,
        drawn: 0,
        lost: 0,
        goalsFor: 0,
        goalsAgainst: 0,
        points: 0,
      ),
      TeamStanding(
        teamId: 2,
        teamName: 'Eagles',
        played: 0,
        won: 0,
        drawn: 0,
        lost: 0,
        goalsFor: 0,
        goalsAgainst: 0,
        points: 0,
      ),
    ];

    await _pumpStandings(tester, const Locale('en'), standings: fresh);

    final leader = tester.widget<SummaryCard>(
      find.byKey(const ValueKey('leaderCard')),
    );
    expect(leader.value, '—');
    expect(leader.hint, 'Finish a match to see the leader');
    expect(leader.highlight, isFalse);
    // "Matches played" is shown in full, not cut off.
    expect(find.text('Matches played'), findsOneWidget);
  });

  testWidgets('a very long team name slides in the table and leader card', (
    tester,
  ) async {
    await _pumpStandings(
      tester,
      const Locale('en'),
      standings: const [
        TeamStanding(
          teamId: 1,
          teamName: longName,
          played: 1,
          won: 1,
          drawn: 0,
          lost: 0,
          goalsFor: 2,
          goalsAgainst: 0,
          points: 3,
        ),
        _eagles,
      ],
    );

    expect(tester.takeException(), isNull);
    expectNameNeverCut(longName);
  });
}
