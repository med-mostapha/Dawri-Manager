import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tournament_organizer/main.dart';
import 'package:tournament_organizer/utils/locale_storage.dart';
import 'package:tournament_organizer/utils/theme_mode_storage.dart';
import 'package:tournament_organizer/utils/user_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('the Home button switches the whole app and saves the choice', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        initialLocale: const Locale('en'),
        localeStorage: LocaleStorage(),
        initialThemeMode: ThemeMode.light,
        themeModeStorage: ThemeModeStorage(),
        initialUserName: 'Ahmed',
        userStorage: UserStorage(),
      ),
    );
    await tester.pump();

    MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.light);

    await tester.tap(find.byKey(const ValueKey('themeModeButton')));
    // Rebuild, then let the theme cross-fade (AnimatedTheme) finish.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(app().themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byKey(const ValueKey('themeModeButton'))))
          .brightness,
      Brightness.dark,
    );
    // The button now offers the way back.
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

    // Saved for the next launch.
    expect(
      await tester.runAsync(() => ThemeModeStorage().load()),
      ThemeMode.dark,
    );

    // And back.
    await tester.tap(find.byKey(const ValueKey('themeModeButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(app().themeMode, ThemeMode.light);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });
}
