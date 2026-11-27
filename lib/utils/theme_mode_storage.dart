import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the light/dark choice across app launches.
///
/// Nothing saved means "follow the phone" ([ThemeMode.system]).
class ThemeModeStorage {
  static const _key = 'theme_mode';

  /// The saved mode, or [ThemeMode.system] if none was saved (or it can't
  /// be read).
  Future<ThemeMode> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      return switch (prefs.getString(_key)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (error) {
      // A storage problem must never stop the app from starting.
      debugPrint('Could not read the saved theme: $error');
      return ThemeMode.system;
    }
  }

  Future<void> save(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode.name);
    } catch (error) {
      debugPrint('Could not save the theme: $error');
    }
  }
}
