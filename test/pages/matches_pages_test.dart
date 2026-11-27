import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/long_names.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tabs/match_details_page.dart';
import 'package:tournament_organizer/pages/tabs/matches_page.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/viewmodels/goal_view_model.dart';
import 'package:tournament_organizer/viewmodels/player_view_model.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';
import 'package:tournament_organizer/widgets/match_card.dart';
import 'package:tournament_organizer/widgets/status_chip.dart';

/// Fixed data instead of SQLite.
class _FakeDb extends DatabaseHelper {
  _FakeDb({
    this.matches = const [],
    this.goals = const [],
    this.firstTeamName = 'Eagles',
  }) : super.forTesting('unused.db');

  final List<Match> matches;
  final List<Goal> goals;
  final String firstTeamName;

  @override
  Future<List<Team>> getTeamsByTournament(int tournamentId) async => [
    Team(id: 1, tournamentId: 1, name: firstTeamName),
    Team(id: 2, tournamentId: 1, name: 'Falcons'),
    Team(id: 3, tournamentId: 1, name: 'Hope'),
    Team(id: 4, tournamentId: 1, name: 'Stars'),
  ];

  @override
  Future<List<Match>> getMatchesByTournament(int tournamentId) async => matches;

  @override
  Future<List<Goal>> getGoalsByTournament(int tournamentId) async => goals;
}

class _FakeTournamentViewModel extends TournamentViewModel {
  _FakeTournamentViewModel({this.readyRound, this.champion})
    : super(DatabaseHelper.forTesting('unused.db'));

  final int? readyRound;
  final int? champion;

  @override
  Future<int?> findRoundReadyToAdvance(Tournament tournament) async =>
      readyRound;

  @override
  Future<int?> findChampion(Tournament tournament) async => champion;
}

class _FakeGoalViewModel extends GoalViewModel {
  _FakeGoalViewModel(this.fixed, {this.playerPrefix = 'Player'})
    : super(DatabaseHelper.forTesting('u.db'));

  final List<Goal> fixed;
  final String playerPrefix;

  @override
  List<Goal> get goals => fixed;

  @override
  String? playerName(int playerId) => '$playerPrefix $playerId';

  @override
  Future<void> loadGoals(int matchId) async {}
}

class _FakePlayerViewModel extends PlayerViewModel {
  _FakePlayerViewModel() : super(DatabaseHelper.forTesting('unused.db'));

  @override
  Future<void> loadPlayers(int teamId) async {}
}

final _league = Tournament(id: 1, name: 'League', createdAt: 'now');

const _finished = Match(
  id: 10,
  tournamentId: 1,
  homeTeamId: 1,
  awayTeamId: 2,
  roundNumber: 1,
  status: MatchStatus.finished,
);
const _finished2 = Match(
  id: 11,
  tournamentId: 1,
  homeTeamId: 3,
  awayTeamId: 4,
  roundNumber: 1,
  status: MatchStatus.finished,
);
const _scheduled = Match(
  id: 12,
  tournamentId: 1,
  homeTeamId: 1,
  awayTeamId: 3,
  roundNumber: 2,
);

const _goals = [
  Goal(id: 1, matchId: 10, playerId: 7, teamId: 1, minute: 12),
  Goal(id: 2, matchId: 10, playerId: 7, teamId: 1, minute: 40),
  Goal(id: 3, matchId: 10, playerId: 9, teamId: 2, minute: 70),
];

Widget _app(
  Widget home, {
  required TournamentViewModel tournaments,
  GoalViewModel? goals,
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<TournamentViewModel>.value(value: tournaments),
      ChangeNotifierProvider<PlayerViewModel>(
        create: (_) => _FakePlayerViewModel(),
      ),
      ChangeNotifierProvider<GoalViewModel>.value(
        value: goals ?? _FakeGoalViewModel(const []),
      ),
    ],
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
      home: Scaffold(body: home),
    ),
  );
}

void main() {
  group('Matches tab', () {
    testWidgets('header, round status chips and match cards with scores', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          MatchesPage(
            tournament: _league,
            databaseHelper: _FakeDb(
              matches: const [_finished, _finished2, _scheduled],
              goals: _goals,
            ),
          ),
          tournaments: _FakeTournamentViewModel(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('3 matches'), findsOneWidget);
      expect(find.byType(MatchCard), findsNWidgets(3));
      expect(find.text('2 - 1'), findsOneWidget);
      expect(find.text('VS'), findsOneWidget);

      final round1 = tester.widget<StatusChip>(
        find.byKey(const ValueKey('roundStatus-1')),
      );
      final round2 = tester.widget<StatusChip>(
        find.byKey(const ValueKey('roundStatus-2')),
      );
      expect(round1.finished, isTrue);
      expect(round1.label, 'Completed');
      expect(round2.finished, isFalse);
      expect(round2.label, 'Upcoming');
    });

    testWidgets('a half-played round says In progress', (tester) async {
      const half = Match(
        id: 13,
        tournamentId: 1,
        homeTeamId: 2,
        awayTeamId: 4,
        roundNumber: 1,
      );

      await tester.pumpWidget(
        _app(
          MatchesPage(
            tournament: _league,
            databaseHelper: _FakeDb(matches: const [_finished, half]),
          ),
          tournaments: _FakeTournamentViewModel(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('In progress'), findsOneWidget);
      expect(find.text('2 matches'), findsOneWidget);
    });

    testWidgets('champion banner uses the gold leader colours', (tester) async {
      final cup = Tournament(
        id: 1,
        name: 'Cup',
        createdAt: 'now',
        matchType: MatchType.knockout,
      );

      await tester.pumpWidget(
        _app(
          MatchesPage(
            tournament: cup,
            databaseHelper: _FakeDb(matches: const [_finished]),
          ),
          tournaments: _FakeTournamentViewModel(champion: 1),
        ),
      );
      await tester.pumpAndSettle();

      final banner = tester.widget<Card>(
        find.byKey(const ValueKey('championBanner')),
      );
      expect(banner.color, AppStatusColors.light.leaderContainer);
      // Singular, not "1 matches".
      expect(find.text('1 match'), findsOneWidget);
      expect(find.text('Champion: Eagles'), findsOneWidget);
    });

    testWidgets('empty tab offers to generate the schedule', (tester) async {
      await tester.pumpWidget(
        _app(
          MatchesPage(tournament: _league, databaseHelper: _FakeDb()),
          tournaments: _FakeTournamentViewModel(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No matches yet'), findsOneWidget);
      expect(find.text('Generate Schedule'), findsOneWidget);
    });

    testWidgets('Arabic + dark theme renders without errors', (tester) async {
      await tester.pumpWidget(
        _app(
          MatchesPage(
            tournament: _league,
            databaseHelper: _FakeDb(
              matches: const [_finished, _finished2, _scheduled],
              goals: _goals,
            ),
          ),
          tournaments: _FakeTournamentViewModel(readyRound: 1),
          locale: const Locale('ar'),
          theme: AppTheme.dark(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('مكتملة'), findsOneWidget);
      expect(find.text('قادمة'), findsOneWidget);
      expect(find.byKey(const ValueKey('nextRoundCard')), findsOneWidget);
    });
  });

  group('Match details', () {
    Future<void> pumpDetails(
      WidgetTester tester,
      Match match, {
      Locale locale = const Locale('en'),
      ThemeData? theme,
    }) async {
      await tester.pumpWidget(
        _app(
          MatchDetailsPage(
            match: match,
            tournament: _league,
            databaseHelper: _FakeDb(),
          ),
          tournaments: _FakeTournamentViewModel(),
          goals: _FakeGoalViewModel(
            _goals.map((g) => g.copyWith(matchId: match.id)).toList(),
          ),
          locale: locale,
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('score card with status chip; open match has visible '
        'goal edit/delete', (tester) async {
      await pumpDetails(tester, _scheduled);

      expect(find.byKey(const ValueKey('scoreCard')), findsOneWidget);
      // Team 2 isn't in this match, so its goal doesn't count.
      expect(find.text('2 - 0'), findsOneWidget);
      expect(find.text('Scheduled'), findsOneWidget);
      expect(find.text('Player 7 (12′)'), findsOneWidget);
      expect(find.byTooltip('Edit Goal'), findsNWidgets(3));
      expect(find.byTooltip('Delete goal'), findsNWidgets(3));
    });

    testWidgets('the edit icon opens the goal dialog', (tester) async {
      await pumpDetails(tester, _scheduled);

      await tester.tap(find.byTooltip('Edit Goal').first);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Edit Goal'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a finished match hides the goal actions', (tester) async {
      await pumpDetails(tester, _finished);

      expect(find.text('Finished'), findsOneWidget);
      expect(find.byTooltip('Edit Goal'), findsNothing);
      expect(find.byTooltip('Delete goal'), findsNothing);
    });

    testWidgets('Arabic + dark theme renders without errors', (tester) async {
      await pumpDetails(
        tester,
        _scheduled,
        locale: const Locale('ar'),
        theme: AppTheme.dark(),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('long names', () {
    testWidgets('match cards slide a very long team name', (tester) async {
      await tester.pumpWidget(
        _app(
          MatchesPage(
            tournament: _league,
            databaseHelper: _FakeDb(
              matches: const [_finished, _scheduled],
              goals: _goals,
              firstTeamName: longName,
            ),
          ),
          tournaments: _FakeTournamentViewModel(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expectNameNeverCut(longName);
    });

    testWidgets('match details: score card team and goal scorer slide', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          MatchDetailsPage(
            match: _scheduled,
            tournament: _league,
            databaseHelper: _FakeDb(firstTeamName: longArabicName),
          ),
          tournaments: _FakeTournamentViewModel(),
          goals: _FakeGoalViewModel(
            _goals.map((g) => g.copyWith(matchId: _scheduled.id)).toList(),
            playerPrefix: longName,
          ),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expectNameNeverCut(longArabicName);
      expectNameNeverCut('$longName 7');
    });
  });
}
