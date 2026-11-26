import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the language the user picked, across app launches.
class LocaleStorage {
  LocaleStorage({this.supportedLanguageCodes = const {'ar', 'en'}});

  static const _key = 'selected_language_code';

  /// Saved values outside this set are ignored (e.g. a language that was
  /// removed in a later version).
  final Set<String> supportedLanguageCodes;

  /// The saved language, or `null` if none was saved (or it can't be read).
  Future<Locale?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_key);

      if (code == null || !supportedLanguageCodes.contains(code)) {
        return null;
      }

      return Locale(code);
    } catch (error) {
      // A storage problem must never stop the app from starting.
      debugPrint('Could not read the saved language: $error');
      return null;
    }
  }

  Future<void> save(Locale locale) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, locale.languageCode);
    } catch (error) {
      debugPrint('Could not save the language: $error');
    }
  }
}
