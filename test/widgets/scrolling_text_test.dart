import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/widgets/scrolling_text.dart';

const _short = 'Eagles';
const _long =
    'The Very Long Name Of A Neighbourhood Football Club That Never Fits';

Future<void> _pump(
  WidgetTester tester,
  String text, {
  TextDirection direction = TextDirection.ltr,
  bool disableAnimations = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Center(
              child: SizedBox(width: 200, child: ScrollingText(text)),
            ),
          ),
        ),
      ),
    ),
  );
}

double _offset(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

double _maxOffset(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable))
    .position
    .maxScrollExtent;

void main() {
  testWidgets('a text that fits is a plain Text and never moves', (
    tester,
  ) async {
    await _pump(tester, _short);
    await tester.pump(const Duration(seconds: 5));

    expect(find.text(_short), findsOneWidget);
    expect(find.byType(Scrollable), findsNothing);
  });

  testWidgets('a long text slides to the very end, then jumps to the start', (
    tester,
  ) async {
    await _pump(tester, _long);

    // Full text is there (no "…"), at the start, waiting.
    final text = tester.widget<Text>(find.text(_long));
    expect(text.overflow, isNot(TextOverflow.ellipsis));
    expect(_offset(tester), 0);
    expect(_maxOffset(tester), greaterThan(0));

    await tester.pump(const Duration(milliseconds: 1500)); // pause at start
    await tester.pumpAndSettle(); // slide to the end
    expect(_offset(tester), _maxOffset(tester));

    // Pause at the end: it stays on the last letters.
    await tester.pump(const Duration(milliseconds: 1000));
    expect(_offset(tester), _maxOffset(tester));

    // Then it shows the start again in one step: no backwards slide.
    await tester.pump(const Duration(milliseconds: 500));
    expect(_offset(tester), 0);
    expect(tester.hasRunningAnimations, isFalse);

    // And the cycle starts again.
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(_offset(tester), _maxOffset(tester));
  });

  test('fade only on edges that hide text, so the last letter is clear', () {
    // At the start: only the end edge hides text.
    expect(edgeFades(0, 120), (start: false, end: true));
    // Sliding: both edges hide text.
    expect(edgeFades(60, 120), (start: true, end: true));
    // At the end: the last letters are fully visible (no end fade).
    expect(edgeFades(120, 120), (start: true, end: false));
  });

  testWidgets('Arabic (RTL) starts from the right and slides left', (
    tester,
  ) async {
    await _pump(tester, _long, direction: TextDirection.rtl);

    final scrollable = tester.widget<Scrollable>(find.byType(Scrollable));
    // Offset 0 is the right edge, where Arabic text starts.
    expect(scrollable.axisDirection, AxisDirection.left);
  });

  testWidgets('with "Remove animations" it shows an ellipsis and stays', (
    tester,
  ) async {
    await _pump(tester, _long, disableAnimations: true);
    await tester.pump(const Duration(seconds: 5));

    expect(find.byType(Scrollable), findsNothing);
    expect(
      tester.widget<Text>(find.text(_long)).overflow,
      TextOverflow.ellipsis,
    );
  });

  testWidgets('leaving the screen stops the timer (no pending timers)', (
    tester,
  ) async {
    await _pump(tester, _long);
    await tester.pumpWidget(const SizedBox());
    // The test framework fails here by itself if a timer is still pending.
  });

  testWidgets('works inside IntrinsicHeight and dialogs (intrinsic sizes)', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(child: ScrollingText(_long)),
                    Expanded(child: Container(height: 10)),
                  ],
                ),
              ),
              Builder(
                builder: (context) => TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(
                      title: ScrollingText(_long),
                      actions: [ScrollingText(_short)],
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text(_long), findsNWidgets(2));
  });
}
