import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/theme/app_theme.dart';
import 'package:tournament_organizer/theme/app_typography.dart';

void main() {
  group('light scheme follows docs/design/DESIGN.md', () {
    final colors = AppTheme.light().colorScheme;

    final expected = <String, (Color, int)>{
      'primary': (colors.primary, 0xFF006B2A),
      'onPrimary': (colors.onPrimary, 0xFFFFFFFF),
      'primaryContainer': (colors.primaryContainer, 0xFF15863A),
      // DESIGN.md: #F7FFF2; white for contrast and to match dark mode.
      'onPrimaryContainer': (colors.onPrimaryContainer, 0xFFFFFFFF),
      'secondary': (colors.secondary, 0xFF406657),
      'tertiary': (colors.tertiary, 0xFF785600),
      'tertiaryFixed': (colors.tertiaryFixed, 0xFFFFDEA6),
      'error': (colors.error, 0xFFBA1A1A),
      'surface': (colors.surface, 0xFFF6FAF6),
      'surfaceContainerLow': (colors.surfaceContainerLow, 0xFFF0F5F0),
      'surfaceContainer': (colors.surfaceContainer, 0xFFEBEFEB),
      'surfaceContainerHigh': (colors.surfaceContainerHigh, 0xFFE5E9E5),
      'onSurface': (colors.onSurface, 0xFF181D1A),
      'onSurfaceVariant': (colors.onSurfaceVariant, 0xFF3F4A3E),
      'outline': (colors.outline, 0xFF6F7A6D),
      'outlineVariant': (colors.outlineVariant, 0xFFBECABA),
    };

    expected.forEach((role, pair) {
      test(role, () => expect(pair.$1, Color(pair.$2)));
    });
  });

  test('dark scheme is generated from the seed, brand roles pinned', () {
    final dark = AppTheme.dark();
    final generated = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1B8A3D),
      brightness: Brightness.dark,
    );

    expect(dark.brightness, Brightness.dark);
    expect(
      dark.colorScheme,
      generated.copyWith(
        primary: AppColors.brand,
        onPrimary: AppColors.onBrand,
        primaryContainer: AppColors.brand,
        onPrimaryContainer: AppColors.onBrand,
        inversePrimary: const Color(0xFF006B2A),
        surfaceTint: AppColors.brand,
        error: AppColors.danger,
        onError: AppColors.onDanger,
      ),
    );
  });

  group('one brand green in both modes', () {
    double contrast(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      final (hi, lo) = la > lb ? (la, lb) : (lb, la);
      return (hi + 0.05) / (lo + 0.05);
    }

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      test('$name: tiles and FAB use the brand green', () {
        expect(theme.colorScheme.primaryContainer, AppColors.brand);
        expect(theme.colorScheme.onPrimaryContainer, AppColors.onBrand);
        expect(
          theme.floatingActionButtonTheme.backgroundColor,
          AppColors.brand,
        );
        expect(
          theme.floatingActionButtonTheme.foregroundColor,
          AppColors.onBrand,
        );
      });

      test('$name: selected tab is a brand pill with a white icon', () {
        final nav = theme.navigationBarTheme;
        expect(nav.indicatorColor, AppColors.brand);
        expect(
          nav.iconTheme!.resolve({WidgetState.selected})!.color,
          AppColors.onBrand,
        );
        expect(
          nav.iconTheme!.resolve({})!.color,
          theme.colorScheme.onSurfaceVariant,
        );
      });

      test('$name: brand green stands out (>= 3:1) and its text reads '
          '(>= 4.5:1)', () {
        final c = theme.colorScheme;
        expect(contrast(AppColors.brand, c.surface), greaterThanOrEqualTo(3));
        expect(
          contrast(AppColors.brand, c.surfaceContainerLow),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrast(AppColors.onBrand, AppColors.brand),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });

  test('both themes carry the status colours', () {
    expect(
      AppTheme.light().extension<AppStatusColors>(),
      AppStatusColors.light,
    );
    expect(AppTheme.dark().extension<AppStatusColors>(), AppStatusColors.dark);
    expect(AppStatusColors.light.leaderGold, const Color(0xFFB8860B));
    expect(AppStatusColors.light.finished, const Color(0xFF1B8A3D));
  });

  test('headlines use Rubik, body text the platform font', () {
    final text = AppTheme.light().textTheme;

    expect(text.displaySmall!.fontFamily, 'Rubik');
    expect(text.headlineSmall!.fontFamily, 'Rubik');
    expect(text.headlineSmall!.fontSize, 20);
    expect(text.bodyMedium!.fontFamily, isNot('Rubik'));
    expect(text.bodyMedium!.fontSize, 14);
    expect(text.labelSmall!.fontSize, 11);
  });

  test('cards and dialogs use the design radii', () {
    final theme = AppTheme.light();

    expect(
      theme.cardTheme.shape,
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
    );
    expect(theme.cardTheme.color, theme.colorScheme.surfaceContainerLow);
    expect(
      theme.dialogTheme.shape,
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
    );
  });

  test('cards: soft shadow in light, flat in dark, no colour tint', () {
    final light = AppTheme.light().cardTheme;
    final dark = AppTheme.dark().cardTheme;

    expect(light.elevation, greaterThan(0));
    expect(light.shadowColor!.a, lessThan(1)); // soft, not a hard black
    expect(dark.elevation, 0);
    expect(light.surfaceTintColor, Colors.transparent);
  });

  test('tabular helper turns on same-width digits', () {
    expect(
      AppTypography.textTheme.headlineMedium.tabular.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('statusColors works under the $name theme', (tester) async {
      late AppStatusColors read;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              read = context.statusColors;
              return const Scaffold(body: Card(child: Text('ok')));
            },
          ),
        ),
      );

      expect(read, theme.extension<AppStatusColors>());
      expect(tester.takeException(), isNull);
    });
  }

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('$name: filled buttons are brand green with white text', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: FilledButton(onPressed: () {}, child: const Text('Next')),
          ),
        ),
      );

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      final expected = name == 'dark'
          ? AppColors.brand
          : AppColors.light.primary;
      expect(material.color, expected);
      expect(material.textStyle?.color, AppColors.onBrand);
    });
  }

  test('dark: no pale mint green left', () {
    const mint = Color(0xFF75DC84);
    final dark = AppTheme.dark();
    expect(dark.colorScheme.primary, AppColors.brand);
    expect(dark.colorScheme.onPrimary, AppColors.onBrand);
    expect(AppStatusColors.dark.finished, isNot(mint));
    expect(AppStatusColors.dark.positive, isNot(mint));
  });

  for (final (name, theme, status) in [
    ('light', AppTheme.light(), AppStatusColors.light),
    ('dark', AppTheme.dark(), AppStatusColors.dark),
  ]) {
    test('$name: one red for delete, errors and negative numbers', () {
      expect(theme.colorScheme.error, AppColors.danger);
      expect(theme.colorScheme.onError, AppColors.onDanger);
      expect(status.negative, AppColors.danger);
      expect(theme.extension<AppStatusColors>()!.negative, AppColors.danger);
    });
  }

  test('dark: no pale pink red left', () {
    const pink = Color(0xFFFFB4AB);
    expect(AppTheme.dark().colorScheme.error, isNot(pink));
    expect(AppStatusColors.dark.negative, isNot(pink));
  });

  test('system buttons bar is transparent, without the grey scrim', () {
    for (final b in Brightness.values) {
      final style = AppTheme.systemOverlay(b);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
    }
    expect(
      AppTheme.systemOverlay(Brightness.light)
          .systemNavigationBarIconBrightness,
      Brightness.dark,
    );
    expect(
      AppTheme.systemOverlay(Brightness.dark).systemNavigationBarIconBrightness,
      Brightness.light,
    );
  });
}
