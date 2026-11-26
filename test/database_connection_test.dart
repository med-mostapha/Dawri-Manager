import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/utils/date_utils.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp();
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  test('concurrent first calls share one connection', () async {
    final helper = DatabaseHelper.forTesting(
      join(tempDirectory.path, 'test.db'),
    );

    final connections = await Future.wait([
      helper.database,
      helper.database,
      helper.database,
    ]);

    expect(identical(connections[0], connections[1]), isTrue);
    expect(identical(connections[1], connections[2]), isTrue);
    await helper.close();
  });

  test('every method uses the shared connection', () async {
    final helper = DatabaseHelper.forTesting(
      join(tempDirectory.path, 'test.db'),
    );
    final shared = await helper.database;

    // Match and goal methods used to open their own connection.
    await helper.insertTournament(Tournament(name: 'L', createdAt: getNow()));
    final tournamentId = (await helper.getTournaments()).single.id!;
    await helper.getMatchesByTournament(tournamentId);
    await helper.getGoalsByTournament(tournamentId);

    expect(identical(await helper.database, shared), isTrue);
    expect(shared.isOpen, isTrue);
    await helper.close();
  });

  test('close() then reuse reopens the database with its data', () async {
    final helper = DatabaseHelper.forTesting(
      join(tempDirectory.path, 'test.db'),
    );
    await helper.insertTournament(
      Tournament(name: 'Kept', createdAt: getNow()),
    );
    final first = await helper.database;

    await helper.close();
    expect(first.isOpen, isFalse);

    final tournaments = await helper.getTournaments();
    expect(tournaments.single.name, 'Kept');
    expect((await helper.database).isOpen, isTrue);

    await helper.close();
    // Closing twice is harmless.
    await helper.close();
  });

  test('a failed open is retried on the next call', () async {
    final path = join(tempDirectory.path, 'test.db');
    final helper = DatabaseHelper.forTesting(path);

    // A folder where the database file should be makes opening fail.
    final blocker = await Directory(path).create();
    await expectLater(helper.database, throwsA(anything));

    await blocker.delete();

    // The failure must not be cached: this call opens successfully.
    expect((await helper.database).isOpen, isTrue);
    await helper.close();
  });
}
