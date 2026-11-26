import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/models/match.dart';
import 'package:tournament_organizer/models/team.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/date_utils.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';

void main() {
  late DatabaseHelper databaseHelper;
  late TournamentViewModel viewModel;
  late Directory tempDirectory;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp();
    final path = join(tempDirectory.path, 'test.db');

    databaseHelper = DatabaseHelper.forTesting(path);
    viewModel = TournamentViewModel(databaseHelper);
  });

  tearDown(() async {
    viewModel.dispose();
    await databaseHelper.close();
    await tempDirectory.delete(recursive: true);
  });

  Future<Tournament> createTournament() async {
    final tournament = Tournament(name: 'League A', createdAt: getNow());

    await databaseHelper.insertTournament(tournament);

    final tournaments = await databaseHelper.getTournaments();
    return tournaments.single;
  }

  Future<void> createTeams(int tournamentId, int count) async {
    final names = ['Lions', 'Eagles', 'Tigers', 'Wolves', 'Bears'];

    for (var i = 0; i < count; i++) {
      await databaseHelper.insertTeam(
        Team(tournamentId: tournamentId, name: names[i]),
      );
    }
  }

  test('generates and saves the schedule successfully', () async {
    final tournament = await createTournament();
    await createTeams(tournament.id!, 4);

    final success = await viewModel.generateSchedule(tournament);

    final matches = await databaseHelper.getMatchesByTournament(tournament.id!);

    expect(success, isTrue);
    expect(matches.length, 12);
    expect(viewModel.error, isNull);
  });

  test('rejects schedule generation with fewer than two teams', () async {
    final tournament = await createTournament();
    await createTeams(tournament.id!, 1);

    final success = await viewModel.generateSchedule(tournament);

    expect(success, isFalse);
    expect(viewModel.error, AppError.notEnoughTeams);
  });

  test('prevents generating the schedule twice', () async {
    final tournament = await createTournament();
    await createTeams(tournament.id!, 4);

    final firstAttempt = await viewModel.generateSchedule(tournament);
    final secondAttempt = await viewModel.generateSchedule(tournament);

    final matches = await databaseHelper.getMatchesByTournament(tournament.id!);

    expect(firstAttempt, isTrue);
    expect(secondAttempt, isFalse);
    expect(matches.length, 12);
    expect(viewModel.error, AppError.scheduleAlreadyGenerated);
  });

  group('knockout progression', () {
    Future<Tournament> createKnockout(int teamCount) async {
      await databaseHelper.insertTournament(
        Tournament(
          name: 'Cup',
          createdAt: getNow(),
          matchType: MatchType.knockout,
        ),
      );
      final tournament = (await databaseHelper.getTournaments()).single;
      await createTeams(tournament.id!, teamCount);

      final draw = await viewModel.generateKnockoutDraw(tournament);
      expect(await viewModel.confirmKnockoutDraw(tournament, draw!), isTrue);
      return tournament;
    }

    /// Finishes every scheduled match in [round], the home team winning.
    Future<void> finishRound(Tournament tournament, int round) async {
      final matches = await databaseHelper.getMatchesByRound(
        tournament.id!,
        round,
      );
      for (final match in matches) {
        await databaseHelper.finishMatch(
          match.id!,
          winnerTeamId: match.homeTeamId,
        );
      }
    }

    test('no round is ready while round 1 is still being played', () async {
      final tournament = await createKnockout(4);

      expect(await viewModel.findRoundReadyToAdvance(tournament), isNull);

      // Finish only one of the two matches.
      final first = (await databaseHelper.getMatchesByRound(
        tournament.id!,
        1,
      )).first;
      await databaseHelper.finishMatch(
        first.id!,
        winnerTeamId: first.homeTeamId,
      );

      expect(await viewModel.findRoundReadyToAdvance(tournament), isNull);
    });

    test('round 1 is ready once every match is finished, '
        'even if the next-round dialog was cancelled', () async {
      final tournament = await createKnockout(4);
      await finishRound(tournament, 1);

      // Nothing created round 2 (the user cancelled the dialog).
      expect(await viewModel.findRoundReadyToAdvance(tournament), 1);
      expect(await viewModel.findChampion(tournament), isNull);
    });

    test('no round is ready after the next round was created', () async {
      final tournament = await createKnockout(4);
      await finishRound(tournament, 1);

      final next = await viewModel.generateNextKnockoutRound(tournament, 1);
      expect(
        await viewModel.confirmNextKnockoutRound(tournament, 1, next!),
        isTrue,
      );

      expect(await viewModel.findRoundReadyToAdvance(tournament), isNull);
    });

    test(
      'finishing the final crowns a champion and needs no new round',
      () async {
        final tournament = await createKnockout(4);
        await finishRound(tournament, 1);
        final next = await viewModel.generateNextKnockoutRound(tournament, 1);
        await viewModel.confirmNextKnockoutRound(tournament, 1, next!);

        expect(await viewModel.findChampion(tournament), isNull);

        await finishRound(tournament, 2);
        final finalMatch = (await databaseHelper.getMatchesByRound(
          tournament.id!,
          2,
        )).single;

        expect(await viewModel.findRoundReadyToAdvance(tournament), isNull);
        expect(await viewModel.findChampion(tournament), finalMatch.homeTeamId);
        expect(finalMatch.status, MatchStatus.finished);
      },
    );

    test('league tournaments never report knockout progress', () async {
      final tournament = await createTournament();
      await createTeams(tournament.id!, 2);
      await viewModel.generateSchedule(tournament);
      for (final match in await databaseHelper.getMatchesByTournament(
        tournament.id!,
      )) {
        await databaseHelper.finishMatch(match.id!);
      }

      expect(await viewModel.findRoundReadyToAdvance(tournament), isNull);
      expect(await viewModel.findChampion(tournament), isNull);
    });
  });
}
