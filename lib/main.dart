import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/pages/home_page.dart';
import 'package:tournament_organizer/pages/onboarding_page.dart';
import 'package:tournament_organizer/viewmodels/goal_view_model.dart';
import 'package:tournament_organizer/viewmodels/player_view_model.dart';
import 'package:tournament_organizer/viewmodels/standings_view_model.dart';
import 'package:tournament_organizer/viewmodels/team_view_model.dart';
import 'package:tournament_organizer/viewmodels/top_scorers_view_model.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/utils/locale_storage.dart';
import 'package:tournament_organizer/utils/theme_mode_storage.dart';
import 'package:tournament_organizer/utils/user_storage.dart';

import 'generated/l10n.dart';

/// The app's language when the user hasn't picked one yet.
const defaultLocale = Locale('ar');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw behind Android's system bars on every version (already the
  // default from Android 15), so they can take the app's colours.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final localeStorage = LocaleStorage();
  final savedLocale = await localeStorage.load();

  final themeModeStorage = ThemeModeStorage();
  final savedThemeMode = await themeModeStorage.load();

  final userStorage = UserStorage();
  final onboardingDone = await userStorage.isOnboardingDone();
  final savedUserName = onboardingDone ? await userStorage.loadName() : null;

  runApp(
    MyApp(
      initialLocale: savedLocale ?? defaultLocale,
      localeStorage: localeStorage,
      initialThemeMode: savedThemeMode,
      themeModeStorage: themeModeStorage,
      initialUserName: savedUserName,
      userStorage: userStorage,
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.initialLocale = defaultLocale,
    required this.localeStorage,
    this.initialThemeMode = ThemeMode.system,
    required this.themeModeStorage,
    this.initialUserName,
    required this.userStorage,
  });

  final Locale initialLocale;
  final LocaleStorage localeStorage;

  /// [ThemeMode.system] follows the phone until the user picks one.
  final ThemeMode initialThemeMode;
  final ThemeModeStorage themeModeStorage;

  /// `null` until the onboarding is finished: the app then opens on the
  /// onboarding instead of Home.
  final String? initialUserName;
  final UserStorage userStorage;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ValueNotifier<Locale> _locale = ValueNotifier(
    widget.initialLocale,
  );
  late final ValueNotifier<ThemeMode> _themeMode = ValueNotifier(
    widget.initialThemeMode,
  );
  late final ValueNotifier<String?> _userName = ValueNotifier(
    widget.initialUserName,
  );

  void _changeLanguage(Locale locale) {
    _locale.value = locale;
    widget.localeStorage.save(locale);
  }

  @override
  void dispose() {
    _locale.dispose();
    _themeMode.dispose();
    _userName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DatabaseHelper databaseServices = DatabaseHelper.instance;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TournamentViewModel(databaseServices),
        ),
        ChangeNotifierProvider(create: (_) => TeamViewModel(databaseServices)),
        ChangeNotifierProvider(
          create: (_) => PlayerViewModel(databaseServices),
        ),
        ChangeNotifierProvider(create: (_) => GoalViewModel(databaseServices)),
        ChangeNotifierProvider(
          create: (_) => StandingsViewModel(databaseServices),
        ),
        ChangeNotifierProvider(
          create: (_) => TopScorersViewModel(databaseServices),
        ),
      ],
      child: ListenableBuilder(
        listenable: Listenable.merge([_locale, _themeMode, _userName]),
        builder: (context, child) {
          return MaterialApp(
            localizationsDelegates: [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            debugShowCheckedModeBanner: false,
            title: 'Dawri Manager',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _themeMode.value,
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: AppTheme.systemOverlay(Theme.of(context).brightness),
              child: child!,
            ),
            home: Builder(
              builder: (context) {
                final userName = _userName.value;

                if (userName == null) {
                  return OnboardingPage(
                    onLanguageChanged: _changeLanguage,
                    onFinished: (name) async {
                      await widget.userStorage.completeOnboarding(name);
                      _userName.value = name;
                    },
                  );
                }

                return HomePage(
                  title: S.of(context).pageHomeTitle,
                  userName: userName,
                  onLanguageChanged: _changeLanguage,
                  onThemeModeChanged: (mode) {
                    _themeMode.value = mode;
                    widget.themeModeStorage.save(mode);
                  },
                  onUserNameChanged: (name) {
                    _userName.value = name;
                    widget.userStorage.saveName(name);
                  },
                );
              },
            ),
            locale: _locale.value,
          );
        },
      ),
    );
  }
}
