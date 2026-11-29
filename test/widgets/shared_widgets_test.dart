import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/widgets/alert_dialog.dart';
import 'package:tournament_organizer/widgets/empty_state.dart';
import 'package:tournament_organizer/widgets/entity_card.dart';
import 'package:tournament_organizer/widgets/error_state.dart';
import 'package:tournament_organizer/widgets/match_card.dart';
import 'package:tournament_organizer/widgets/scrolling_text.dart';
import 'package:tournament_organizer/widgets/search_line.dart';
import 'package:tournament_organizer/widgets/section_header.dart';
import 'package:tournament_organizer/widgets/status_chip.dart';
import 'package:tournament_organizer/widgets/summary_card.dart';

const _longName = 'نادي الأصدقاء الرياضي الكبير للمحترفين في الحارة الشمالية';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  ThemeData? theme,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  // A small phone.
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light(),
      locale: locale,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Every shared widget, with long Arabic text where text can be long.
final _widgets = <String, Widget>{
  'SearchLine closed': SearchLine(
    open: false,
    label: const ScrollingText(_longName),
    hintText: 'Search',
    controller: TextEditingController(),
    focusNode: FocusNode(),
    onChanged: (_) {},
    onToggle: () {},
  ),
  'SearchLine open': SearchLine(
    open: true,
    label: const ScrollingText(_longName),
    hintText: _longName,
    controller: TextEditingController(text: _longName),
    focusNode: FocusNode(),
    onChanged: (_) {},
    onToggle: () {},
    actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.swap_vert))],
  ),
  'EmptyState': EmptyState(
    icon: Icons.groups_outlined,
    title: _longName,
    hint: _longName,
    action: FilledButton(onPressed: () {}, child: const Text('Go')),
  ),
  'ErrorState': ErrorState(message: _longName, onRetry: () {}),
  'StatusChip finished': const StatusChip(finished: true),
  'StatusChip scheduled': const StatusChip(finished: false),
  'SectionHeader': SectionHeader(
    title: '6 teams',
    icon: Icons.groups,
    subtitle: _longName,
    trailing: IconButton(onPressed: () {}, icon: const Icon(Icons.refresh)),
  ),
  'SummaryCard row': const Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: SummaryCard(label: 'Teams', value: '6'),
      ),
      Expanded(
        child: SummaryCard(label: 'Matches played', value: '12'),
      ),
      Expanded(
        child: SummaryCard(
          icon: Icons.emoji_events,
          label: 'Leader',
          value: _longName,
          highlight: true,
        ),
      ),
    ],
  ),
  'EntityCard': EntityCard(
    icon: Icons.shield,
    iconShape: EntityIconShape.circle,
    title: _longName,
    subtitle: const Row(
      children: [
        Icon(Icons.people),
        Flexible(child: Text('11 players', overflow: TextOverflow.ellipsis)),
      ],
    ),
    trailing: [
      IconButton(onPressed: () {}, icon: const Icon(Icons.edit_outlined)),
      IconButton(onPressed: () {}, icon: const Icon(Icons.delete_outline)),
    ],
    onTap: () {},
  ),
  'MatchCard finished': MatchCard(
    homeName: _longName,
    awayName: 'صقور الجنوب',
    isFinished: true,
    homeScore: 12,
    awayScore: 10,
    winner: MatchWinner.home,
    onTap: () {},
  ),
  'MatchCard scheduled': const MatchCard(
    homeName: 'Team A',
    awayName: _longName,
    isFinished: false,
  ),
  'BracketMatchCard': const SizedBox(
    width: 260,
    child: BracketMatchCard(
      homeName: _longName,
      awayName: 'Team B',
      isFinished: true,
      homeScore: 3,
      awayScore: 1,
      winner: MatchWinner.home,
    ),
  ),
};

void main() {
  group('no layout errors in light/dark, ar/en, normal and 2x text', () {
    _widgets.forEach((name, widget) {
      testWidgets(name, (tester) async {
        for (final theme in [AppTheme.light(), AppTheme.dark()]) {
          for (final locale in const [Locale('ar'), Locale('en')]) {
            for (final scale in const [1.0, 2.0]) {
              await _pump(
                tester,
                widget,
                theme: theme,
                locale: locale,
                textScale: scale,
              );

              expect(
                tester.takeException(),
                isNull,
                reason:
                    '$name ${theme.brightness.name} '
                    '${locale.languageCode} x$scale',
              );
            }
          }
        }
      });
    });
  });

  testWidgets('ErrorState shows a localized Retry that calls back', (
    tester,
  ) async {
    var retried = 0;
    await _pump(
      tester,
      ErrorState(message: 'Could not load', onRetry: () => retried++),
    );

    await tester.tap(find.text('Retry'));
    expect(retried, 1);
    expect(find.text('Could not load'), findsOneWidget);
  });

  testWidgets('StatusChip labels and colours follow the match state', (
    tester,
  ) async {
    await _pump(
      tester,
      const Column(
        children: [
          StatusChip(finished: true),
          StatusChip(finished: false),
          StatusChip(finished: true, label: 'Completed'),
        ],
      ),
    );

    final finished = tester.widget<Text>(find.text('Finished'));
    final scheduled = tester.widget<Text>(find.text('Scheduled'));

    expect(finished.style!.color, AppStatusColors.light.finished);
    expect(scheduled.style!.color, AppStatusColors.light.scheduled);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('MatchCard shows VS before the match and the score after', (
    tester,
  ) async {
    await _pump(
      tester,
      const Column(
        children: [
          MatchCard(homeName: 'A', awayName: 'B', isFinished: false),
          MatchCard(
            homeName: 'C',
            awayName: 'D',
            isFinished: true,
            homeScore: 2,
            awayScore: 1,
          ),
        ],
      ),
    );

    expect(find.text('VS'), findsOneWidget);
    expect(find.text('2 - 1'), findsOneWidget);
    // No onTap: no chevron promising a page that doesn't open.
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('Arabic: each score stays next to its own team', (tester) async {
    await _pump(
      tester,
      const MatchCard(
        homeName: 'Home',
        awayName: 'Away',
        isFinished: true,
        homeScore: 2,
        awayScore: 1,
      ),
      locale: const Locale('ar'),
    );

    // RTL: the home team is on the right, so its score (2) must be too.
    final home = tester.getCenter(find.text('Home'));
    final away = tester.getCenter(find.text('Away'));
    expect(home.dx, greaterThan(away.dx));
    expect(find.text('1 - 2'), findsOneWidget);
  });

  testWidgets('MatchCard with onTap is tappable and shows a chevron', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      MatchCard(
        homeName: 'A',
        awayName: 'B',
        isFinished: false,
        onTap: () => taps++,
      ),
    );

    await tester.tap(find.byType(MatchCard));
    expect(taps, 1);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('BracketMatchCard highlights the winner row', (tester) async {
    await _pump(
      tester,
      const SizedBox(
        width: 260,
        child: BracketMatchCard(
          homeName: 'Winners',
          awayName: 'Losers',
          isFinished: true,
          homeScore: 2,
          awayScore: 0,
          winner: MatchWinner.home,
        ),
      ),
    );

    final colors = AppTheme.light().colorScheme;
    final winnerRow = tester.widget<Container>(
      find
          .ancestor(of: find.text('Winners'), matching: find.byType(Container))
          .first,
    );

    expect(winnerRow.color, colors.primaryContainer);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('SummaryCard highlight uses the gold leader colours', (
    tester,
  ) async {
    await _pump(
      tester,
      const SummaryCard(label: 'Leader', value: 'Eagles', highlight: true),
    );

    final card = tester.widget<Card>(find.byType(Card));
    expect(card.color, AppStatusColors.light.leaderContainer);
  });

  testWidgets('EntityCard runs tap and its trailing actions', (tester) async {
    var taps = 0;
    var edits = 0;

    await _pump(
      tester,
      EntityCard(
        icon: Icons.shield,
        title: 'Eagles',
        onTap: () => taps++,
        trailing: [
          IconButton(
            onPressed: () => edits++,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );

    await tester.tap(find.text('Eagles'));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    expect(taps, 1);
    expect(edits, 1);
  });

  testWidgets('delete dialog button uses the error colour', (tester) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDeleteDialog(
            context: context,
            title: 'Delete?',
            message: 'Sure?',
            onConfirm: () async {},
          ),
          child: const Text('open'),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(
      button.style!.backgroundColor!.resolve({}),
      AppTheme.light().colorScheme.error,
    );
  });
}
