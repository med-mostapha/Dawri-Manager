import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/pages/onboarding_page.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_theme.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Future<void> Function(String) onFinished,
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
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
      home: OnboardingPage(onFinished: onFinished, onLanguageChanged: (_) {}),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _next() => find.byKey(const ValueKey('onboardingNext'));

void main() {
  testWidgets('Next walks through the three intro pages to the name page', (
    tester,
  ) async {
    await _pump(tester, onFinished: (_) async {});

    expect(find.text('Welcome to Dawri Manager'), findsOneWidget);
    expect(find.byKey(const ValueKey('onboardingBack')), findsNothing);

    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(find.text('Leagues and cups'), findsOneWidget);

    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(find.text('Results and stats'), findsOneWidget);

    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(find.text("What's your name?"), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    // Skip makes no sense once on the last page.
    expect(find.byKey(const ValueKey('onboardingSkip')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('onboardingBack')));
    await tester.pumpAndSettle();
    expect(find.text('Results and stats'), findsOneWidget);
  });

  testWidgets('Skip still asks for the name', (tester) async {
    await _pump(tester, onFinished: (_) async {});

    await tester.tap(find.byKey(const ValueKey('onboardingSkip')));
    await tester.pumpAndSettle();

    expect(find.text("What's your name?"), findsOneWidget);
    expect(find.byKey(const ValueKey('onboardingNameField')), findsOneWidget);
  });

  testWidgets('an empty name is refused, a name is passed on trimmed', (
    tester,
  ) async {
    final finished = <String>[];
    await _pump(tester, onFinished: (name) async => finished.add(name));

    await tester.tap(find.byKey(const ValueKey('onboardingSkip')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('onboardingNameField')),
      '   ',
    );
    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name.'), findsOneWidget);
    expect(finished, isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('onboardingNameField')),
      '  Ahmed ',
    );
    await tester.pump();
    expect(find.text('Please enter your name.'), findsNothing);

    await tester.tap(_next());
    await tester.pumpAndSettle();
    expect(finished, ['Ahmed']);
  });

  testWidgets('Arabic by default texts, dark theme, no overflow', (
    tester,
  ) async {
    await _pump(
      tester,
      onFinished: (_) async {},
      locale: const Locale('ar'),
      theme: AppTheme.dark(),
    );

    expect(find.text('مرحبًا بك في مدير الدوري'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    // Brand green, not the pale mint of a generated dark scheme.
    final button = tester.widget<Material>(
      find.descendant(
        of: find.byKey(const ValueKey('onboardingNext')),
        matching: find.byType(Material),
      ),
    );
    expect(button.color, AppColors.brand);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small phone with the keyboard open', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    addTearDown(tester.view.reset);

    await _pump(tester, onFinished: (_) async {});
    await tester.tap(find.byKey(const ValueKey('onboardingSkip')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
