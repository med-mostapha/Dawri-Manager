import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/home_page.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';
import 'package:tournament_organizer/widgets/entity_card.dart';
import 'package:tournament_organizer/widgets/error_state.dart';

/// Serves fixed data so the page needs no database.
class _FakeTournamentViewModel extends TournamentViewModel {
  _FakeTournamentViewModel({this.fixed = const [], this.fixedError})
    : super(DatabaseHelper.forTesting('unused.db'));

  final List<Tournament> fixed;
  final AppError? fixedError;

  @override
  List<Tournament> get tournaments => fixed;

  @override
  bool get isLoading => false;

  @override
  AppError? get error => fixedError;

  @override
  Future<void> loadTournaments() async {}
}

final _tournaments = [
  Tournament(
    id: 1,
    name: 'Ramadan Friends League',
    createdAt: '2026-03-15 20:30',
    matchType: MatchType.singleRound,
  ),
  Tournament(
    id: 2,
    name: 'Summer Cup',
    createdAt: '2026-05-02 18:00',
    matchType: MatchType.knockout,
  ),
  Tournament(
    id: 3,
    name: 'Companies Championship',
    createdAt: '2026-06-10 09:15',
    matchType: MatchType.homeAndAway,
  ),
];

Future<void> _pumpHome(
  WidgetTester tester,
  TournamentViewModel viewModel, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TournamentViewModel>.value(
      value: viewModel,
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
        home: HomePage(title: 'Dawri Manager', onLanguageChanged: (_) {}),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('summary card counts the tournaments', (tester) async {
    await _pumpHome(tester, _FakeTournamentViewModel(fixed: _tournaments));

    expect(find.byKey(const ValueKey('tournamentsSummary')), findsOneWidget);
    expect(find.text('Your tournaments'), findsOneWidget);
    expect(find.text('3 tournaments'), findsOneWidget);
  });

  testWidgets('one card per tournament with a readable date and format', (
    tester,
  ) async {
    await _pumpHome(tester, _FakeTournamentViewModel(fixed: _tournaments));

    expect(find.byType(EntityCard), findsNWidgets(3));
    expect(find.text('Ramadan Friends League'), findsOneWidget);
    // Not the raw stored "2026-03-15 20:30".
    expect(find.text('Mar 15, 2026'), findsOneWidget);
    expect(find.text('2026-03-15 20:30'), findsNothing);
    expect(find.text('Single round'), findsOneWidget);
    expect(find.text('Knockout'), findsOneWidget);
    expect(find.text('Home and away'), findsOneWidget);
  });

  testWidgets('extended FAB says Create tournament and opens the dialog', (
    tester,
  ) async {
    await _pumpHome(tester, _FakeTournamentViewModel(fixed: _tournaments));

    await tester.tap(find.text('Create tournament'));
    await tester.pumpAndSettle();

    expect(find.text('Add Championship'), findsOneWidget);
  });

  testWidgets('delete icon is red and asks for confirmation', (tester) async {
    await _pumpHome(tester, _FakeTournamentViewModel(fixed: _tournaments));

    final icon = tester.widget<Icon>(
      find.byIcon(Icons.delete_outline_rounded).first,
    );
    expect(icon.color, AppTheme.light().colorScheme.error);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Delete Ramadan Friends League?'), findsOneWidget);
  });

  testWidgets('empty list shows the placeholder, not the summary', (
    tester,
  ) async {
    await _pumpHome(tester, _FakeTournamentViewModel());

    expect(find.text('No tournament yet!'), findsOneWidget);
    expect(find.byKey(const ValueKey('tournamentsSummary')), findsNothing);
  });

  testWidgets('load error shows the shared error state with reload', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      _FakeTournamentViewModel(fixedError: AppError.loadFailed),
    );

    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text('Reload tournaments'), findsOneWidget);
  });

  testWidgets('Arabic + dark theme: plural text, Arabic date, no errors', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      _FakeTournamentViewModel(fixed: _tournaments),
      locale: const Locale('ar'),
      theme: AppTheme.dark(),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('3 بطولات'), findsOneWidget);
    expect(find.text('إنشاء بطولة'), findsOneWidget);
    expect(find.textContaining('مارس'), findsOneWidget);
  });

  test('formatStoredDate keeps text it cannot parse', () {
    expect(formatStoredDate('now', 'en'), 'now');
  });
}
