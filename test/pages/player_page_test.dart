import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/long_names.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/pages/tabs/player_page.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/viewmodels/player_view_model.dart';
import 'package:tournament_organizer/widgets/error_state.dart';

/// Serves fixed players so the page needs no database.
class _FakePlayerViewModel extends PlayerViewModel {
  _FakePlayerViewModel({this.fixed = const [], this.fixedError})
    : super(DatabaseHelper.forTesting('unused.db'));

  final List<Player> fixed;
  final AppError? fixedError;

  @override
  List<Player> get players => fixed;

  @override
  bool get isLoading => false;

  @override
  AppError? get error => fixedError;

  @override
  Future<void> loadPlayers(int teamId) async {}
}

final _players = [
  Player(id: 1, teamId: 1, name: 'Ahmed', age: 21),
  Player(id: 2, teamId: 1, name: 'Khalid'),
  Player(id: 3, teamId: 1, name: 'Omar', age: 19),
];

Future<void> _pumpPlayers(
  WidgetTester tester,
  PlayerViewModel viewModel, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
  String teamName = 'Eagles',
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<PlayerViewModel>.value(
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
        home: PlayerPage(team: Team(id: 1, tournamentId: 1, name: teamName)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('header, rows with age, visible edit and red delete', (
    tester,
  ) async {
    await _pumpPlayers(tester, _FakePlayerViewModel(fixed: _players));

    expect(find.text('3 players'), findsOneWidget);
    expect(find.text('Eagles'), findsWidgets);
    expect(find.text('Age: 21'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(3));

    final delete = tester.widget<Icon>(find.byIcon(Icons.delete_outline).first);
    expect(delete.color, AppTheme.light().colorScheme.error);
    expect(find.text('Add Player'), findsOneWidget);
  });

  testWidgets('edit icon opens the edit dialog', (tester) async {
    await _pumpPlayers(tester, _FakePlayerViewModel(fixed: _players));

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Edit Player'), findsWidgets);
  });

  testWidgets('empty and error states use the shared widgets', (tester) async {
    await _pumpPlayers(tester, _FakePlayerViewModel());
    expect(find.text('No players yet'), findsOneWidget);

    await _pumpPlayers(
      tester,
      _FakePlayerViewModel(fixedError: AppError.loadFailed),
    );
    expect(find.byType(ErrorState), findsOneWidget);
  });

  testWidgets('Arabic + dark theme: plural header, no layout errors', (
    tester,
  ) async {
    await _pumpPlayers(
      tester,
      _FakePlayerViewModel(fixed: _players),
      locale: const Locale('ar'),
      theme: AppTheme.dark(),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('3 لاعبين'), findsOneWidget);
  });

  testWidgets('a very long player name slides instead of being cut', (
    tester,
  ) async {
    await _pumpPlayers(
      tester,
      _FakePlayerViewModel(
        fixed: [Player(id: 1, teamId: 1, name: longName, age: 20)],
      ),
    );

    expectNameNeverCut(longName);
  });

  group('search', () {
    final toggle = find.byKey(const ValueKey('playerSearchToggle'));
    final field = find.byKey(const ValueKey('playerSearchField'));
    final teamLine = find.descendant(
      of: find.byType(ListView),
      matching: find.text('Eagles'),
    );

    testWidgets('the team name line turns into the search bar', (tester) async {
      await _pumpPlayers(tester, _FakePlayerViewModel(fixed: _players));

      expect(teamLine, findsOneWidget);
      expect(
        (tester.getCenter(toggle).dy - tester.getCenter(teamLine).dy).abs(),
        lessThan(4),
      );

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(teamLine, findsNothing);
      expect(field, findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(teamLine, findsOneWidget);
    });

    testWidgets('filters by name, with a message when nothing matches', (
      tester,
    ) async {
      await _pumpPlayers(tester, _FakePlayerViewModel(fixed: _players));
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      await tester.enterText(field, 'kha');
      await tester.pump();
      expect(find.text('Khalid'), findsOneWidget);
      expect(find.text('Ahmed'), findsNothing);
      expect(find.text('3 players'), findsOneWidget);

      await tester.enterText(field, 'zzz');
      await tester.pump();
      expect(find.text('No player matches your search'), findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.text('Ahmed'), findsOneWidget);
    });

    testWidgets('Arabic: opens without layout errors', (tester) async {
      await _pumpPlayers(
        tester,
        _FakePlayerViewModel(fixed: _players),
        locale: const Locale('ar'),
      );
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('البحث عن لاعب'), findsOneWidget);
    });

    testWidgets('a very long team name slides instead of being cut', (
      tester,
    ) async {
      await _pumpPlayers(
        tester,
        _FakePlayerViewModel(fixed: _players),
        teamName: longName,
      );

      expect(tester.takeException(), isNull);
      expectNameNeverCut(longName);
    });
  });
}
