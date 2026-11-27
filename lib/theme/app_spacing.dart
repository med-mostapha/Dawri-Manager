/// Spacing and sizes from docs/design/DESIGN.md (8pt system).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Bottom padding of scrolling lists, so the extended FAB never covers
  /// the last item.
  static const double fabClearance = 100;

  /// Width of one round column in the knockout bracket.
  static const double bracketColumnWidth = 260;
}

/// Corner radii from docs/design/DESIGN.md.
abstract final class AppRadius {
  static const double sm = 4;
  static const double base = 8;
  static const double md = 12;

  /// Cards and banners.
  static const double lg = 16;

  /// Dialogs and sheets.
  static const double xl = 24;
}
