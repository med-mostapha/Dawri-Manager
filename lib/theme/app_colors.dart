import 'package:flutter/material.dart';

/// Colours of the "Pitchside M3" design system (docs/design/DESIGN.md).
///
/// This is the only place in `lib/` (with the rest of `lib/theme/`) where
/// colour values may be written. Widgets read colours from
/// `Theme.of(context).colorScheme` or `context.statusColors`.
abstract final class AppColors {
  /// Pitch green: the seed the dark scheme is generated from.
  static const seed = Color(0xFF1B8A3D);

  /// The one brand green, the same in light and dark mode (icon tiles,
  /// FABs, winner highlights). WCAG contrast: 4.2-4.4:1 on the light
  /// background/cards and 3.7-4.0:1 on the dark ones (>= 3:1 for UI), and
  /// white text on it 4.66:1 (>= 4.5:1). #006B2A would be only 2.8:1 on dark.
  static const brand = Color(0xFF15863A);
  static const onBrand = Color(0xFFFFFFFF);

  /// The one red (delete icons and buttons, errors, negative numbers), the
  /// same in light and dark mode, with white text on it.
  static const danger = Color(0xFFBA1A1A);
  static const onDanger = Color(0xFFFFFFFF);

  /// Light scheme, value for value from DESIGN.md.
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF006B2A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: brand,
    // DESIGN.md has #F7FFF2; pure white reads a little better and matches dark.
    onPrimaryContainer: onBrand,
    primaryFixed: Color(0xFF91F99E),
    primaryFixedDim: Color(0xFF75DC84),
    onPrimaryFixed: Color(0xFF002108),
    onPrimaryFixedVariant: Color(0xFF00531F),
    secondary: Color(0xFF406657),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFC2ECD8),
    onSecondaryContainer: Color(0xFF466C5D),
    secondaryFixed: Color(0xFFC2ECD8),
    secondaryFixedDim: Color(0xFFA6D0BD),
    onSecondaryFixed: Color(0xFF002116),
    onSecondaryFixedVariant: Color(0xFF284E40),
    tertiary: Color(0xFF785600),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF986D00),
    onTertiaryContainer: Color(0xFFFFFBFF),
    tertiaryFixed: Color(0xFFFFDEA6),
    tertiaryFixedDim: Color(0xFFF7BD48),
    onTertiaryFixed: Color(0xFF271900),
    onTertiaryFixedVariant: Color(0xFF5D4200),
    error: danger,
    onError: onDanger,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFF6FAF6),
    onSurface: Color(0xFF181D1A),
    onSurfaceVariant: Color(0xFF3F4A3E),
    surfaceDim: Color(0xFFD7DBD7),
    surfaceBright: Color(0xFFF6FAF6),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF0F5F0),
    surfaceContainer: Color(0xFFEBEFEB),
    surfaceContainerHigh: Color(0xFFE5E9E5),
    surfaceContainerHighest: Color(0xFFDFE4E0),
    outline: Color(0xFF6F7A6D),
    outlineVariant: Color(0xFFBECABA),
    inverseSurface: Color(0xFF2D312F),
    onInverseSurface: Color(0xFFEDF2EE),
    inversePrimary: Color(0xFF75DC84),
    surfaceTint: Color(0xFF006E2B),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  /// Dark scheme: DESIGN.md defines only light values and says both modes
  /// come from one seed. The generated green roles (a pale mint) and red
  /// roles (a pale pink) are replaced by the brand green and [danger], so
  /// the app's green and red are the same in light and dark. The other dark
  /// roles stay generated.
  static final dark =
      ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      ).copyWith(
        primary: brand,
        onPrimary: onBrand,
        primaryContainer: brand,
        onPrimaryContainer: onBrand,
        // The light primary, as the inverse.
        inversePrimary: const Color(0xFF006B2A),
        surfaceTint: brand,
        error: danger,
        onError: onDanger,
      );
}

/// Colours the Material [ColorScheme] has no role for.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.finished,
    required this.scheduled,
    required this.leaderGold,
    required this.leaderContainer,
    required this.onLeaderContainer,
    required this.positive,
    required this.negative,
  });

  /// A finished match ("status-finished").
  final Color finished;

  /// A scheduled / upcoming match.
  final Color scheduled;

  /// The #1 trophy in standings and top scorers ("leader-gold").
  final Color leaderGold;

  /// Background of the leader / champion highlight cards.
  final Color leaderContainer;
  final Color onLeaderContainer;

  /// Positive and negative numbers, e.g. goal difference.
  final Color positive;
  final Color negative;

  static const light = AppStatusColors(
    finished: Color(0xFF1B8A3D),
    scheduled: Color(0xFF3F4A3E),
    leaderGold: Color(0xFFB8860B),
    leaderContainer: Color(0xFFFFDEA6),
    onLeaderContainer: Color(0xFF271900),
    positive: Color(0xFF1B8A3D),
    negative: AppColors.danger,
  );

  static const dark = AppStatusColors(
    finished: AppColors.brand,
    scheduled: Color(0xFFBECABA),
    leaderGold: Color(0xFFF7BD48),
    leaderContainer: Color(0xFF5D4200),
    onLeaderContainer: Color(0xFFFFDEA6),
    positive: AppColors.brand,
    negative: AppColors.danger,
  );

  @override
  AppStatusColors copyWith({
    Color? finished,
    Color? scheduled,
    Color? leaderGold,
    Color? leaderContainer,
    Color? onLeaderContainer,
    Color? positive,
    Color? negative,
  }) {
    return AppStatusColors(
      finished: finished ?? this.finished,
      scheduled: scheduled ?? this.scheduled,
      leaderGold: leaderGold ?? this.leaderGold,
      leaderContainer: leaderContainer ?? this.leaderContainer,
      onLeaderContainer: onLeaderContainer ?? this.onLeaderContainer,
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
    );
  }

  @override
  AppStatusColors lerp(AppStatusColors? other, double t) {
    if (other == null) return this;

    return AppStatusColors(
      finished: Color.lerp(finished, other.finished, t)!,
      scheduled: Color.lerp(scheduled, other.scheduled, t)!,
      leaderGold: Color.lerp(leaderGold, other.leaderGold, t)!,
      leaderContainer: Color.lerp(leaderContainer, other.leaderContainer, t)!,
      onLeaderContainer: Color.lerp(
        onLeaderContainer,
        other.onLeaderContainer,
        t,
      )!,
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  /// Status colours of the current theme (light or dark).
  AppStatusColors get statusColors =>
      Theme.of(this).extension<AppStatusColors>() ?? AppStatusColors.light;
}
