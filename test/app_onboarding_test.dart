import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tournament_organizer/main.dart';
import 'package:tournament_organizer/pages/home_page.dart';
import 'package:tournament_organizer/pages/onboarding_page.dart';
import 'package:tournament_organizer/utils/locale_storage.dart';
import 'package:tournament_organizer/utils/theme_mode_storage.dart';
import 'package:tournament_organizer/utils/user_storage.dart';

Widget _app({String? userName}) => MyApp(
  initialLocale: const Locale('en'),
  localeStorage: LocaleStorage(),
  initialThemeMode: ThemeMode.light,
  themeModeStorage: ThemeModeStorage(),
  initialUserName: userName,
  userStorage: UserStorage(),
);

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('first launch: onboarding, then Home greets by name', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump();

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    await tester.tap(find.byKey(const ValueKey('onboardingSkip')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('onboardingNameField')),
      'Ahmed',
    );
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('onboardingNext')));
      // Let the SharedPreferences write finish.
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();

    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Hello, Ahmed'), findsOneWidget);

    // Saved for the next launch: the onboarding won't show again.
    final storage = UserStorage();
    expect(await tester.runAsync(storage.isOnboardingDone), isTrue);
    expect(await tester.runAsync(storage.loadName), 'Ahmed');
  });

  testWidgets('later launches open Home directly', (tester) async {
    await tester.pumpWidget(_app(userName: 'Ahmed'));
    await tester.pump();

    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.text('Hello, Ahmed'), findsOneWidget);
  });

  testWidgets('changing the name on Home updates and saves it', (tester) async {
    await tester.pumpWidget(_app(userName: 'Ahmed'));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('editUserNameButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('editUserNameField')),
      ' Sidi ',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Sidi'), findsOneWidget);
    expect(await tester.runAsync(UserStorage().loadName), 'Sidi');
  });
}
