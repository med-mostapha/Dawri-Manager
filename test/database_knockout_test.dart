import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/goal.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/player.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/utils/schedule_generator.dart';

Matcher _throwsAppError(AppError error) =>
    throwsA(isA<AppException>().having((e) => e.error, 'error', error));

/// The match rules enforced inside DatabaseHelper transactions.
void main() {
  late Directory tempDirectory;
  late DatabaseHelper db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp();
    db = DatabaseHelper.forTesting(join(tempDirectory.path, 'test.db'));
  });

  tearDown(() async {
    await db.close();
    await tempDirectory.delete(recursive: true);
  });

  /// Creates a tournament of [type] with 4 teams, one player each.
  Future<int> createTournament(MatchType type) async {
    await db.insertTournament(
      Tournament(name: type.name, createdAt: getNow(), matchType: type),
    );
    final tournamentId = (await db.getTournaments())
        .firstWhere((t) => t.matchType == type)
        .id!;

    for (final name in ['A', 'B', 'C', 'D']) {
      await db.insertTeam(Team(tournamentId: tournamentId, name: name));
      final team = (await db.getTeamsByTournament(tournamentId))
          .firstWhere((t) => t.name == name);
      await db.insertPlayer(Player(teamId: team.id!, name: '$name player'));
    }
    return tournamentId;
  }

  Future<List<int>> teamIds(int tournamentId) async =>
      (await db.getTeamsByTournament(tournamentId)).map((t) => t.id!).toList();

  Future<int> playerOf(int teamId) async =>
      (await db.getPlayersByTeamId(teamId)).single.id!;

  /// A 4-team knockout: semi-finals in round 1. If [withFinal], both
  /// semis are finished (home team wins) and the final exists in round 2
  /// with a goal recorded.
  Future<int> createKnockout({bool withFinal = false}) async {
    final tournamentId = await createTournament(MatchType.knockout);
    await db.insertMatches(
      ScheduleGenerator.generateKnockoutDraw(
        tournamentId: tournamentId,
        teamIds: await teamIds(tournamentId),
      ),
    );

    if (withFinal) {
      final semis = await db.getMatchesByRound(tournamentId, 1);
      for (final semi in semis) {
        await db.finishMatch(semi.id!, winnerTeamId: semi.homeTeamId);
      }
      await db.insertMatch(
        Match(
          tournamentId: tournamentId,
          homeTeamId: semis[0].homeTeamId,
          awayTeamId: semis[1].homeTeamId,
          roundNumber: 2,
        ),
      );
      final finalMatch = (await db.getMatchesByRound(tournamentId, 2)).single;
      await db.insertGoal(
        Goal(
          matchId: finalMatch.id!,
          playerId: await playerOf(finalMatch.homeTeamId),
          teamId: finalMatch.homeTeamId,
        ),
      );
    }
    return tournamentId;
  }

  group('finishMatch', () {
    test('a knockout match cannot finish without a winner', () async {
      final tournamentId = await createKnockout();
      final semi = (await db.getMatchesByRound(tournamentId, 1)).first;

      await expectLater(
        db.finishMatch(semi.id!),
        _throwsAppError(AppError.winnerMissing),
      );
      expect(
        (await db.getMatchesByRound(tournamentId, 1)).first.status,
        MatchStatus.scheduled,
      );
    });

    test('the winner must be one of the two teams', () async {
      final tournamentId = await createKnockout();
      final semis = await db.getMatchesByRound(tournamentId, 1);
      final outsider = semis[1].homeTeamId;

      await expectLater(
        db.finishMatch(semis[0].id!, winnerTeamId: outsider),
        _throwsAppError(AppError.unexpected),
      );
    });

    test('a league match can finish without a winner (draws)', () async {
      final tournamentId = await createTournament(MatchType.singleRound);
      await db.insertMatches(
        ScheduleGenerator.generate(
          tournamentId: tournamentId,
          teamIds: await teamIds(tournamentId),
          matchType: MatchType.singleRound,
        ),
      );
      final match = (await db.getMatchesByTournament(tournamentId)).first;

      expect(await db.finishMatch(match.id!), 1);
      final finished = (await db.getMatchesByTournament(tournamentId)).first;
      expect(finished.status, MatchStatus.finished);
      expect(finished.winnerTeamId, isNull);
    });

    test('a finished match cannot be finished again', () async {
      final tournamentId = await createKnockout();
      final semi = (await db.getMatchesByRound(tournamentId, 1)).first;
      await db.finishMatch(semi.id!, winnerTeamId: semi.homeTeamId);

      await expectLater(
        db.finishMatch(semi.id!, winnerTeamId: semi.homeTeamId),
        _throwsAppError(AppError.unexpected),
      );
    });
  });

  group('reopenMatch', () {
    test(
      'reopening a semi-final deletes the scheduled final and its goals',
      () async {
        final tournamentId = await createKnockout(withFinal: true);
        final finalMatch = (await db.getMatchesByRound(tournamentId, 2)).single;
        expect(await db.getGoalsByMatch(finalMatch.id!), hasLength(1));

        final semi = (await db.getMatchesByRound(tournamentId, 1)).first;
        expect(await db.reopenMatch(semi.id!), 1);

        expect(await db.getMatchesByRound(tournamentId, 2), isEmpty);
        expect(await db.getGoalsByMatch(finalMatch.id!), isEmpty);

        final reopened = (await db.getMatchesByRound(tournamentId, 1)).first;
        expect(reopened.status, MatchStatus.scheduled);
        expect(reopened.winnerTeamId, isNull);
        // The other semi-final is untouched.
        expect(
          (await db.getMatchesByRound(tournamentId, 1))[1].status,
          MatchStatus.finished,
        );
      },
    );

    test('reopening is refused once a later round has finished', () async {
      final tournamentId = await createKnockout(withFinal: true);
      final finalMatch = (await db.getMatchesByRound(tournamentId, 2)).single;
      await db.finishMatch(finalMatch.id!, winnerTeamId: finalMatch.homeTeamId);

      final semi = (await db.getMatchesByRound(tournamentId, 1)).first;
      await expectLater(
        db.reopenMatch(semi.id!),
        _throwsAppError(AppError.laterRoundFinished),
      );

      // Nothing was deleted or changed (the transaction rolled back).
      expect(await db.getMatchesByRound(tournamentId, 2), hasLength(1));
      expect(await db.getGoalsByMatch(finalMatch.id!), hasLength(1));
      expect(
        (await db.getMatchesByRound(tournamentId, 1)).first.status,
        MatchStatus.finished,
      );
    });

    test('reopening a league match keeps every other match', () async {
      final tournamentId = await createTournament(MatchType.singleRound);
      await db.insertMatches(
        ScheduleGenerator.generate(
          tournamentId: tournamentId,
          teamIds: await teamIds(tournamentId),
          matchType: MatchType.singleRound,
        ),
      );
      final matches = await db.getMatchesByTournament(tournamentId);
      for (final match in matches) {
        await db.finishMatch(match.id!);
      }

      expect(await db.reopenMatch(matches.first.id!), 1);

      final after = await db.getMatchesByTournament(tournamentId);
      expect(after, hasLength(matches.length));
      expect(
        after.where((m) => m.status == MatchStatus.scheduled),
        hasLength(1),
      );
    });

    test('a scheduled match cannot be reopened', () async {
      final tournamentId = await createKnockout();
      final semi = (await db.getMatchesByRound(tournamentId, 1)).first;

      await expectLater(
        db.reopenMatch(semi.id!),
        _throwsAppError(AppError.unexpected),
      );
    });
  });
}
