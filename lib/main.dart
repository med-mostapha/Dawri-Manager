import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tournament_organizer/database/database_helper.dart';
import 'package:tournament_organizer/pages/home_page.dart';
import 'package:tournament_organizer/viewmodels/goal_view_model.dart';
import 'package:tournament_organizer/viewmodels/player_view_model.dart';
import 'package:tournament_organizer/viewmodels/standings_view_model.dart';
import 'package:tournament_organizer/viewmodels/team_view_model.dart';
import 'package:tournament_organizer/viewmodels/top_scorers_view_model.dart';
import 'package:tournament_organizer/viewmodels/tournament_view_model.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/utils/locale_storage.dart';

import 'generated/l10n.dart';

/// The app's language when the user hasn't picked one yet.
const defaultLocale = Locale('ar');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localeStorage = LocaleStorage();
  final savedLocale = await localeStorage.load();

  runApp(
    MyApp(
      initialLocale: savedLocale ?? defaultLocale,
      localeStorage: localeStorage,
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.initialLocale = defaultLocale,
    required this.localeStorage,
  });

  final Locale initialLocale;
  final LocaleStorage localeStorage;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ValueNotifier<Locale> _locale = ValueNotifier(
    widget.initialLocale,
  );

  @override
  void dispose() {
    _locale.dispose();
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
      child: ValueListenableBuilder<Locale>(
        valueListenable: _locale,
        builder: (context, locale, child) {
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
            themeMode: ThemeMode.system,
            home: Builder(
              builder: (context) {
                return HomePage(
                  title: S.of(context).pageHomeTitle,
                  onLanguageChanged: (locale) {
                    _locale.value = locale;
                    widget.localeStorage.save(locale);
                  },
                );
              },
            ),
            locale: locale,
          );
        },
      ),
    );
  }
}
