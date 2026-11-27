import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'package:tournament_organizer/utils/theme_mode_storage.dart';

/// A storage backend that always fails, like a corrupted preferences file.
class _BrokenStore extends SharedPreferencesStorePlatform {
  @override
  Future<Map<String, Object>> getAll() =>
      Future.error(PlatformException(code: 'broken'));

  @override
  Future<bool> setValue(String valueType, String key, Object value) =>
      Future.error(PlatformException(code: 'broken'));

  @override
  Future<bool> remove(String key) async => false;

  @override
  Future<bool> clear() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  test('nothing saved: follow the phone', () async {
    expect(await ThemeModeStorage().load(), ThemeMode.system);
  });

  test('dark and light survive an app restart', () async {
    await ThemeModeStorage().save(ThemeMode.dark);
    SharedPreferences.resetStatic();
    expect(await ThemeModeStorage().load(), ThemeMode.dark);

    await ThemeModeStorage().save(ThemeMode.light);
    SharedPreferences.resetStatic();
    expect(await ThemeModeStorage().load(), ThemeMode.light);
  });

  test('an unknown saved value falls back to the phone setting', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'purple'});
    expect(await ThemeModeStorage().load(), ThemeMode.system);
  });

  test('a storage failure never stops the app from starting', () async {
    SharedPreferencesStorePlatform.instance = _BrokenStore();

    final storage = ThemeModeStorage();
    expect(await storage.load(), ThemeMode.system);
    await storage.save(ThemeMode.dark); // must not throw
  });
}
