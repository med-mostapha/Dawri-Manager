import 'package:flutter/material.dart';

/// Type scale from docs/design/DESIGN.md.
///
/// Display and headline styles (titles, match scores) use the bundled
/// **Rubik**, which covers Latin and Arabic. Body, title and label styles use
/// the platform font (Roboto + Noto Arabic on Android): DESIGN.md asks for
/// Roboto Flex, but it has no Arabic glyphs and Arabic is the default
/// language, so the system Roboto is the closest match that works offline.
abstract final class AppTypography {
  static const headlineFamily = 'Rubik';

  static TextStyle _rubik(
    double size,
    double height,
    FontWeight weight, [
    double letterSpacing = 0,
  ]) {
    return TextStyle(
      fontFamily: headlineFamily,
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: letterSpacing * size,
    );
  }

  static TextStyle _body(
    double size,
    double height,
    FontWeight weight, [
    double letterSpacing = 0,
  ]) {
    return TextStyle(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: letterSpacing * size,
    );
  }

  static final TextTheme textTheme = TextTheme(
    displaySmall: _rubik(36, 44, FontWeight.w700, -0.02),
    headlineLarge: _rubik(26, 34, FontWeight.w600, -0.01),
    headlineMedium: _rubik(24, 32, FontWeight.w600),
    headlineSmall: _rubik(20, 28, FontWeight.w600),
    titleLarge: _body(18, 24, FontWeight.w600),
    titleMedium: _body(16, 22, FontWeight.w600),
    titleSmall: _body(14, 20, FontWeight.w600),
    bodyLarge: _body(16, 24, FontWeight.w400),
    bodyMedium: _body(14, 20, FontWeight.w400),
    bodySmall: _body(12, 16, FontWeight.w400),
    labelLarge: _body(14, 20, FontWeight.w500, 0.01),
    labelMedium: _body(12, 16, FontWeight.w500, 0.02),
    labelSmall: _body(11, 16, FontWeight.w500, 0.03),
  );
}

extension TabularFigures on TextStyle? {
  /// Same-width digits, so scores and table columns line up.
  TextStyle get tabular => (this ?? const TextStyle()).copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
