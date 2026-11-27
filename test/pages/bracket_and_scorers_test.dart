import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/long_names.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/top_scorer.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/bracket_page.dart';
import 'package:tournament_organizer/pages/tabs/top_scorers_page.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/viewmodels/top_scorers_view_model.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/match_card.dart';

class _FakeDb extends DatabaseHelper {
  _FakeDb({
    this.matches = const [],
    this.fail = false,
    this.firstTeamName = 'Eagles',
  }) : super.forTesting('unused.db');

  final List<Match> matches;
  final bool fail;
  final String firstTeamName;

  @override
  Future<List<Team>> getTeamsByTournament(int tournamentId) async {
    if (fail) throw Exception('disk error');
    return [
      Team(id: 1, tournamentId: 1, name: firstTeamName),
      Team(id: 2, tournamentId: 1, name: 'Falcons'),
      Team(id: 3, tournamentId: 1, name: 'Hope'),
      Team(id: 4, tournamentId: 1, name: 'Stars'),
    ];
  }

  @override
  Future<List<Match>> getMatchesByTournament(int tournamentId) async => matches;

  @override
  Future<List<Goal>> getGoalsByTournament(int tournamentId) async => const [
    Goal(id: 1, matchId: 1, playerId: 1, teamId: 1),
    Goal(id: 2, matchId: 1, playerId: 1, teamId: 1),
  ];
}

class _FakeScorers extends TopScorersViewModel {
  _FakeScorers({this.fixed = const [], this.fixedError})
    : super(DatabaseHelper.forTesting('unused.db'));

  final List<TopScorer> fixed;
  final AppError? fixedError;

  @override
  List<TopScorer> get topScorers => fixed;

  @override
  bool get isLoading => false;

  @override
  AppError? get error => fixedError;

  @override
  Future<void> loadTopScorers(int tournamentId) async {}
}

final _cup = Tournament(
  id: 1,
  name: 'Cup',
  createdAt: 'now',
  matchType: MatchType.knockout,
);

const _bracketMatches = [
  Match(
    id: 1,
    tournamentId: 1,
    homeTeamId: 1,
    awayTeamId: 2,
    roundNumber: 1,
    status: MatchStatus.finished,
    winnerTeamId: 1,
  ),
  Match(id: 2, tournamentId: 1, homeTeamId: 3, awayTeamId: 4, roundNumber: 1),
];

const _scorers = [
  TopScorer(
    playerId: 1,
    playerName: 'Ahmed',
    teamId: 1,
    teamName: 'Eagles',
    goals: 5,
  ),
  TopScorer(
    playerId: 2,
    playerName: 'Khalid',
    teamId: 2,
    teamName: 'Falcons',
    goals: 4,
  ),
  TopScorer(
    playerId: 3,
    playerName: 'Omar',
    teamId: 3,
    teamName: 'Hope',
    goals: 3,
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  TopScorersViewModel? scorers,
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TopScorersViewModel>.value(
      value: scorers ?? _FakeScorers(),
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
        home: Scaffold(body: page),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Bracket', () {
    testWidgets('one BracketMatchCard per match, winner and score shown', (
      tester,
    ) async {
      await _pump(
        tester,
        BracketPage(
          tournament: _cup,
          databaseHelper: _FakeDb(matches: _bracketMatches),
        ),
      );

      expect(find.byType(BracketMatchCard), findsNWidgets(2));
      expect(find.text('Round 1'), findsOneWidget);

      final first = tester.widget<BracketMatchCard>(
        find.byKey(const ValueKey('bracket-1')),
      );
      expect(first.winner, MatchWinner.home);
      expect(first.homeScore, 2);
      // Read-only: no chevron that suggests a tap.
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets('a load failure explains itself and offers Retry', (
      tester,
    ) async {
      await _pump(
        tester,
        BracketPage(tournament: _cup, databaseHelper: _FakeDb(fail: true)),
      );

      expect(find.byType(ErrorState), findsOneWidget);
      expect(
        find.text('Could not load the data. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('Arabic + dark theme renders without errors', (tester) async {
      await _pump(
        tester,
        BracketPage(
          tournament: _cup,
          databaseHelper: _FakeDb(matches: _bracketMatches),
        ),
        locale: const Locale('ar'),
        theme: AppTheme.dark(),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('Top scorers', () {
    testWidgets('hero card for #1, then a row per scorer', (tester) async {
      await _pump(
        tester,
        TopScorersPage(tournament: _cup),
        scorers: _FakeScorers(fixed: _scorers),
      );

      final hero = find.byKey(const ValueKey('topScorerHero'));
      expect(hero, findsOneWidget);
      expect(
        find.descendant(of: hero, matching: find.text('Top scorer')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.text('Ahmed')),
        findsOneWidget,
      );
      expect(find.descendant(of: hero, matching: find.text('5')), findsOne);

      for (final scorer in _scorers) {
        expect(
          find.byKey(ValueKey('scorer-${scorer.playerId}')),
          findsOneWidget,
        );
      }
      // Ranks 2 and 3 are numbers; #1 gets the gold trophy.
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsWidgets);
      final trophies = tester.widgetList<Icon>(find.byIcon(Icons.emoji_events));
      expect(
        trophies.every((i) => i.color == AppStatusColors.light.leaderGold),
        isTrue,
      );
    });

    testWidgets('empty and error states', (tester) async {
      await _pump(tester, TopScorersPage(tournament: _cup));
      expect(find.text('No goals scored yet.'), findsOneWidget);

      await _pump(
        tester,
        TopScorersPage(tournament: _cup),
        scorers: _FakeScorers(fixedError: AppError.loadFailed),
      );
      expect(find.byType(ErrorState), findsOneWidget);
    });

    testWidgets('Arabic + dark theme renders without errors', (tester) async {
      await _pump(
        tester,
        TopScorersPage(tournament: _cup),
        scorers: _FakeScorers(fixed: _scorers),
        locale: const Locale('ar'),
        theme: AppTheme.dark(),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('متصدر الهدافين'), findsOneWidget);
    });
  });

  group('long names', () {
    testWidgets('bracket rows slide a very long team name', (tester) async {
      await _pump(
        tester,
        BracketPage(
          tournament: _cup,
          databaseHelper: _FakeDb(
            matches: _bracketMatches,
            firstTeamName: longName,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expectNameNeverCut(longName);
    });

    testWidgets('top scorers: hero card and rows slide long names', (
      tester,
    ) async {
      await _pump(
        tester,
        TopScorersPage(tournament: _cup),
        scorers: _FakeScorers(
          fixed: const [
            TopScorer(
              playerId: 1,
              playerName: longName,
              teamId: 1,
              teamName: longArabicName,
              goals: 5,
            ),
          ],
        ),
      );

      expect(tester.takeException(), isNull);
      expectNameNeverCut(longName);
      expectNameNeverCut(longArabicName);
    });
  });
}
