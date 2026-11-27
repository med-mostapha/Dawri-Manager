import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tournament_organizer/widgets/scrolling_text.dart';

/// Longer than any card, table cell or app bar on a phone.
const longName =
    'Al Fajr Neighbourhood Sports Club For Amateur Football Players';

/// A long Arabic name, for RTL checks.
const longArabicName =
    'نادي الأصدقاء الرياضي الكبير للمحترفين في الحارة الشمالية';

/// [name] is shown through [ScrollingText] (so it can slide to show the
/// rest) and never as a plain [Text] cut with "…".
void expectNameNeverCut(String name) {
  expect(
    find.byWidgetPredicate((w) => w is ScrollingText && w.text.contains(name)),
    findsWidgets,
    reason: '"$name" should use ScrollingText',
  );
  expect(
    find.byWidgetPredicate(
      (w) =>
          w is Text &&
          (w.data?.contains(name) ?? false) &&
          w.overflow == TextOverflow.ellipsis,
    ),
    findsNothing,
    reason: '"$name" is cut with an ellipsis somewhere',
  );
}
