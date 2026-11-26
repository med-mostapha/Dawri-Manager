import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/tournament.dart';
import 'package:tournament_organizer/pages/tournament_details_page.dart';
import 'package:tournament_organizer/utils/tournament_exporter.dart';
import 'package:tournament_organizer/viewmodels/team_view_model.dart';

/// The Teams tab is visible first; keep it away from the database.
class _FakeTeamViewModel extends TeamViewModel {
  _FakeTeamViewModel() : super(DatabaseHelper.forTesting('unused.db'));

  @override
  Future<void> loadTeams(int tournamentId) async {}
}

class _FakeExporter extends TournamentExporter {
  _FakeExporter(this._result);

  final Future<File> Function() _result;

  @override
  Future<File> exportTournament(int tournamentId) => _result();
}

final _tournament = Tournament(
  id: 1,
  name: 'Cup',
  createdAt: 'now',
  matchType: MatchType.singleRound,
);

Future<void> _pumpPage(
  WidgetTester tester, {
  required TournamentExporter exporter,
  required ShareExportedFile share,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TeamViewModel>(
      create: (_) => _FakeTeamViewModel(),
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: TournamentDetailsPage(
          tournament: _tournament,
          exporter: exporter,
          share: share,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapExport(WidgetTester tester) async {
  await tester.tap(find.byType(PopupMenuButton<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Export Tournament'));
}

void main() {
  testWidgets('a failed export tells the user', (tester) async {
    await _pumpPage(
      tester,
      exporter: _FakeExporter(() async => throw Exception('disk full')),
      share: (_, _) async => fail('share must not be called'),
    );

    await _tapExport(tester);
    await tester.pumpAndSettle();

    expect(find.text('Export failed. Please try again.'), findsOneWidget);
    // The menu comes back so the user can retry.
    expect(find.byType(PopupMenuButton<String>), findsOneWidget);
  });

  testWidgets('a successful export shares the file without an error', (
    tester,
  ) async {
    final file = File('cup_export.zip');
    File? shared;

    await _pumpPage(
      tester,
      exporter: _FakeExporter(() async => file),
      share: (f, subject) async {
        shared = f;
        expect(subject, 'Cup');
      },
    );

    await _tapExport(tester);
    await tester.pumpAndSettle();

    expect(shared, same(file));
    expect(find.text('Export failed. Please try again.'), findsNothing);
  });

  testWidgets('a spinner replaces the menu while exporting', (tester) async {
    final pending = Completer<File>();

    await _pumpPage(
      tester,
      exporter: _FakeExporter(() => pending.future),
      share: (_, _) async {},
    );

    await _tapExport(tester);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsNothing);

    pending.complete(File('done.zip'));
    await tester.pumpAndSettle();

    expect(find.byType(PopupMenuButton<String>), findsOneWidget);
  });
}
