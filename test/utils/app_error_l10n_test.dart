import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/models/app_error.dart';
import 'package:tournament_organizer/utils/app_error_l10n.dart';

void main() {
  test('every AppError has a real message in English and Arabic', () async {
    final english = await S.load(const Locale('en'));
    final englishMessages = {
      for (final error in AppError.values) error: error.message(english),
    };

    final arabic = await S.load(const Locale('ar'));
    final arabicMessages = {
      for (final error in AppError.values) error: error.message(arabic),
    };

    for (final error in AppError.values) {
      final en = englishMessages[error]!;
      final ar = arabicMessages[error]!;

      expect(en.trim(), isNotEmpty, reason: '${error.name} (en)');
      expect(ar.trim(), isNotEmpty, reason: '${error.name} (ar)');
      // A missing Arabic translation would fall back to the English text.
      expect(ar, isNot(en), reason: '${error.name} is not translated');
      // Arabic messages must actually contain Arabic letters.
      expect(
        RegExp(r'[؀-ۿ]').hasMatch(ar),
        isTrue,
        reason: '${error.name} (ar): "$ar"',
      );
    }
  });

  test('appErrorFrom keeps typed errors and falls back otherwise', () {
    expect(
      appErrorFrom(
        const AppException(AppError.playerHasGoals),
        AppError.deleteFailed,
      ),
      AppError.playerHasGoals,
    );
    expect(
      appErrorFrom(StateError('boom'), AppError.deleteFailed),
      AppError.deleteFailed,
    );
  });
}
