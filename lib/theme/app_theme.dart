import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/theme/app_typography.dart';

/// The app's light and dark themes ("Pitchside M3", docs/design/DESIGN.md).
abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light, AppStatusColors.light);

  static ThemeData dark() => _build(AppColors.dark, AppStatusColors.dark);

  /// Android's own back / home / recent-apps strip at the bottom of the
  /// screen: transparent and without the grey scrim Android adds, so it
  /// shows the page behind it; its icons stay readable in [brightness].
  static SystemUiOverlayStyle systemOverlay(Brightness brightness) {
    final icons = brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light;
    return SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      systemNavigationBarIconBrightness: icons,
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: brightness,
    );
  }

  static ThemeData _build(ColorScheme colors, AppStatusColors status) {
    final textTheme = AppTypography.textTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.surface,
      extensions: [status],

      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: colors.surfaceTint,
        titleTextStyle: textTheme.headlineSmall,
      ),

      // Light: a soft shadow lifts cards off the pale background.
      // Dark: shadows barely show; the tonal surface already separates them.
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: colors.brightness == Brightness.light ? 1.5 : 0,
        shadowColor: colors.shadow.withValues(alpha: 0.35),
        // No M3 elevation tint: the card keeps the exact DESIGN.md colour.
        surfaceTintColor: Colors.transparent,
        shape: cardShape,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),

      // Selected tab: brand-green pill with a white icon, in both modes.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainer,
        indicatorColor: AppColors.brand,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.onBrand
                : colors.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),

      // Same brand green in both modes (dark `primary` is a pale mint).
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.brand,
        foregroundColor: AppColors.onBrand,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: colors.outline),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainerHighest,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),

      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),

      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(colors.surfaceContainer),
        headingTextStyle: textTheme.labelMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        dataTextStyle: textTheme.bodyMedium.tabular,
        dividerThickness: 1,
      ),

      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      listTileTheme: ListTileThemeData(iconColor: colors.onSurfaceVariant),

      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
