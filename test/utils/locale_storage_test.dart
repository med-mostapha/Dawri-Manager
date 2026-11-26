import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'package:tournament_organizer/main.dart';
import 'package:tournament_organizer/utils/locale_storage.dart';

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

  test('nothing saved yet: no locale, so the app uses Arabic', () async {
    expect(await LocaleStorage().load(), isNull);
    expect(defaultLocale, const Locale('ar'));
  });

  test('the chosen language survives an app restart', () async {
    await LocaleStorage().save(const Locale('en'));

    // A new LocaleStorage reads it back, as the next launch would.
    SharedPreferences.resetStatic();
    expect(await LocaleStorage().load(), const Locale('en'));
  });

  test('switching back to Arabic is saved too', () async {
    final storage = LocaleStorage();
    await storage.save(const Locale('en'));
    await storage.save(const Locale('ar'));

    expect(await storage.load(), const Locale('ar'));
  });

  test('an unsupported saved language is ignored', () async {
    SharedPreferences.setMockInitialValues({'selected_language_code': 'fr'});

    expect(await LocaleStorage().load(), isNull);
  });

  test('a storage failure never stops the app from starting', () async {
    SharedPreferencesStorePlatform.instance = _BrokenStore();

    final storage = LocaleStorage();
    expect(await storage.load(), isNull);
    // Saving must not throw either.
    await storage.save(const Locale('en'));
  });
}
