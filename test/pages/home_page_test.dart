import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/long_names.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/home_page.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';
import 'package:tournament_organizer/widgets/entity_card.dart';
import 'package:tournament_organizer/widgets/error_state.dart';

/// Serves fixed data so the page needs no database.
class _FakeTournamentViewModel extends TournamentViewModel {
  _FakeTournamentViewModel({
    this.fixed = const [],
    this.fixedError,
    this.loading = false,
  }) : super(DatabaseHelper.forTesting('unused.db'));

  final List<Tournament> fixed;
  final AppError? fixedError;
  final bool loading;

  /// How many times the page asked for a (re)load.
  int loadCalls = 0;

  @override
  List<Tournament> get tournaments => fixed;

  @override
  bool get isLoading => loading;

  @override
  AppError? get error => fixedError;

  @override
  Future<void> loadTournaments() async => loadCalls++;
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
  ValueChanged<ThemeMode>? onThemeModeChanged,
  String? userName,
  ValueChanged<String>? onUserNameChanged,
  bool settle = true,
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
        home: HomePage(
          title: 'Dawri Manager',
          onLanguageChanged: (_) {},
          onThemeModeChanged: onThemeModeChanged,
          userName: userName,
          onUserNameChanged: onUserNameChanged,
        ),
      ),
    ),
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();
}

void main() {
  group('pull to refresh', () {
    testWidgets('no reload button in the app bar', (tester) async {
      await _pumpHome(tester, _FakeTournamentViewModel(fixed: _tournaments));

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.refresh),
        ),
        findsNothing,
      );
    });

    testWidgets('pulling the list down reloads the tournaments', (
      tester,
    ) async {
      final viewModel = _FakeTournamentViewModel(fixed: _tournaments);
      await _pumpHome(tester, viewModel);
      final before = viewModel.loadCalls;

      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();

      expect(viewModel.loadCalls, before + 1);
    });

    testWidgets('pulling the empty state down reloads too', (tester) async {
      final viewModel = _FakeTournamentViewModel();
      await _pumpHome(tester, viewModel);
      final before = viewModel.loadCalls;

      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();

      expect(viewModel.loadCalls, before + 1);
    });

    testWidgets('the cards stay on screen while refreshing', (tester) async {
      final viewModel = _FakeTournamentViewModel(
        fixed: _tournaments,
        loading: true,
      );
      // A spinner never settles, so pump once.
      await _pumpHome(tester, viewModel, settle: false);

      expect(find.byType(EntityCard), findsNWidgets(3));
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  testWidgets('no greeting without a name', (tester) async {
    await _pumpHome(tester, _FakeTournamentViewModel(fixed: _tournaments));

    expect(find.byKey(const ValueKey('userGreeting')), findsNothing);
  });

  testWidgets('greets by name, also when the list is empty', (tester) async {
    await _pumpHome(tester, _FakeTournamentViewModel(), userName: 'Ahmed');

    expect(find.text('Hello, Ahmed'), findsOneWidget);
    expect(find.text('No tournament yet!'), findsOneWidget);
  });

  testWidgets('a long user name is never cut (en and ar)', (tester) async {
    await _pumpHome(
      tester,
      _FakeTournamentViewModel(fixed: _tournaments),
      userName: longName,
    );
    expectNameNeverCut(longName);

    await _pumpHome(
      tester,
      _FakeTournamentViewModel(fixed: _tournaments),
      userName: longArabicName,
      locale: const Locale('ar'),
    );
    expectNameNeverCut(longArabicName);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the edit dialog refuses an empty name and cancel keeps it', (
    tester,
  ) async {
    final changes = <String>[];
    await _pumpHome(
      tester,
      _FakeTournamentViewModel(),
      userName: 'Ahmed',
      onUserNameChanged: changes.add,
    );

    await tester.tap(find.byKey(const ValueKey('editUserNameButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('editUserNameField')), '');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name.'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
  });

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

  testWidgets('dark: delete icon and Delete button use the light red', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      _FakeTournamentViewModel(fixed: _tournaments),
      theme: AppTheme.dark(),
    );

    final icon = tester.widget<Icon>(
      find.byIcon(Icons.delete_outline_rounded).first,
    );
    expect(icon.color, AppColors.danger);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pumpAndSettle();
    final button = tester.widget<Material>(
      find.descendant(
        of: find.widgetWithText(FilledButton, 'Delete'),
        matching: find.byType(Material),
      ),
    );
    expect(button.color, AppColors.danger);
    expect(button.textStyle?.color, AppColors.onDanger);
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

  testWidgets('date and format chip always share one line (no wrapping)', (
    tester,
  ) async {
    for (final scale in const [1.0, 2.0]) {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ChangeNotifierProvider<TournamentViewModel>.value(
          value: _FakeTournamentViewModel(fixed: _tournaments),
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('en'),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: scale,
              maxScaleFactor: scale,
              child: child!,
            ),
            home: HomePage(title: 'Dawri Manager', onLanguageChanged: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'x$scale');

      for (final (date, format) in const [
        ('Mar 15, 2026', 'Single round'),
        ('May 2, 2026', 'Knockout'),
      ]) {
        final dateY = tester.getCenter(find.text(date)).dy;
        final chipY = tester.getCenter(find.text(format)).dy;
        expect((dateY - chipY).abs(), lessThan(4), reason: '$format x$scale');
      }
    }
  });

  testWidgets('summary keeps a gap before "Ready for the pitch"', (
    tester,
  ) async {
    await _pumpHome(tester, _FakeTournamentViewModel(fixed: _tournaments));

    final count = tester.getRect(find.text('3 tournaments'));
    final ready = tester.getRect(find.text('Ready for the pitch'));
    // LTR: the hint starts at least 16px after the count text's column.
    expect(ready.left - count.right, greaterThanOrEqualTo(16));
  });

  testWidgets('a very long tournament name slides instead of being cut', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      _FakeTournamentViewModel(
        fixed: [
          Tournament(
            id: 9,
            name: longName,
            createdAt: '2026-03-15 20:30',
            matchType: MatchType.knockout,
          ),
        ],
      ),
    );

    expectNameNeverCut(longName);
    // The tournament type label uses it too.
    expectNameNeverCut('Knockout');
  });

  group('light/dark button', () {
    testWidgets('in light mode it offers dark and switches to dark', (
      tester,
    ) async {
      ThemeMode? picked;
      await _pumpHome(
        tester,
        _FakeTournamentViewModel(fixed: _tournaments),
        onThemeModeChanged: (mode) => picked = mode,
      );

      expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('themeModeButton')));
      expect(picked, ThemeMode.dark);
    });

    testWidgets('in dark mode it offers light and switches to light', (
      tester,
    ) async {
      ThemeMode? picked;
      await _pumpHome(
        tester,
        _FakeTournamentViewModel(fixed: _tournaments),
        theme: AppTheme.dark(),
        locale: const Locale('ar'),
        onThemeModeChanged: (mode) => picked = mode,
      );

      expect(find.byTooltip('التبديل إلى الوضع الفاتح'), findsOneWidget);
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('themeModeButton')));
      expect(picked, ThemeMode.light);
    });
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('$name: summary icon and "Ready for the pitch" use the brand '
        'green', (tester) async {
      await _pumpHome(
        tester,
        _FakeTournamentViewModel(fixed: _tournaments),
        theme: theme,
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.stadium_outlined));
      expect(icon.color, AppColors.brand);

      final pill = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('readyForPitch')),
      );
      expect((pill.decoration as ShapeDecoration).color, AppColors.brand);
      expect(
        tester.widget<Text>(find.text('Ready for the pitch')).style!.color,
        AppColors.onBrand,
      );
    });
  }
}
