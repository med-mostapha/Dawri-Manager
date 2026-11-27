import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'package:tournament_organizer/utils/user_storage.dart';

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

  test('first launch: onboarding not done, no name', () async {
    final storage = UserStorage();
    expect(await storage.isOnboardingDone(), isFalse);
    expect(await storage.loadName(), isNull);
  });

  test('finishing the onboarding survives an app restart', () async {
    await UserStorage().completeOnboarding('  Ahmed  ');
    SharedPreferences.resetStatic();

    final storage = UserStorage();
    expect(await storage.isOnboardingDone(), isTrue);
    expect(await storage.loadName(), 'Ahmed');
  });

  test('changing the name keeps the onboarding done', () async {
    await UserStorage().completeOnboarding('Ahmed');
    await UserStorage().saveName('Sidi');
    SharedPreferences.resetStatic();

    expect(await UserStorage().isOnboardingDone(), isTrue);
    expect(await UserStorage().loadName(), 'Sidi');
  });

  test('done flag without a usable name shows the onboarding again', () async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'user_name': '   ',
    });
    expect(await UserStorage().isOnboardingDone(), isFalse);
    expect(await UserStorage().loadName(), isNull);
  });

  test('a storage failure never stops the app from starting', () async {
    SharedPreferencesStorePlatform.instance = _BrokenStore();

    final storage = UserStorage();
    expect(await storage.isOnboardingDone(), isFalse);
    expect(await storage.loadName(), isNull);
    await storage.completeOnboarding('Ahmed'); // must not throw
    await storage.saveName('Ahmed'); // must not throw
  });
}
