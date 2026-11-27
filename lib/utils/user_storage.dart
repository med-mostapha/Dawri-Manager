import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the user's name and whether the onboarding was finished,
/// across app launches.
class UserStorage {
  static const _nameKey = 'user_name';
  static const _onboardingDoneKey = 'onboarding_done';

  /// The longest name the onboarding and the edit dialog accept.
  static const maxNameLength = 30;

  /// `true` once the user went through the onboarding and gave a name.
  ///
  /// `false` if it can't be read: showing the onboarding again is better
  /// than not starting at all.
  Future<bool> isOnboardingDone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getBool(_onboardingDoneKey) ?? false) &&
          _clean(prefs.getString(_nameKey)) != null;
    } catch (error) {
      debugPrint('Could not read the onboarding state: $error');
      return false;
    }
  }

  /// The saved name, or `null` if none was saved (or it can't be read).
  Future<String?> loadName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return _clean(prefs.getString(_nameKey));
    } catch (error) {
      debugPrint('Could not read the user name: $error');
      return null;
    }
  }

  /// Saves [name] and marks the onboarding as done, so it never shows again.
  Future<void> completeOnboarding(String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_nameKey, name.trim());
      await prefs.setBool(_onboardingDoneKey, true);
    } catch (error) {
      debugPrint('Could not save the onboarding: $error');
    }
  }

  /// Changes the name later (from Home).
  Future<void> saveName(String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_nameKey, name.trim());
    } catch (error) {
      debugPrint('Could not save the user name: $error');
    }
  }

  static String? _clean(String? name) {
    final trimmed = name?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
