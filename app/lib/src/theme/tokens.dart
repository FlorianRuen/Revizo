/// Spacing and corner radii of the design language (spec 0003).
library;

/// Spacing, on a 4-point grid.
abstract final class Space {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Side margin of a screen.
  static const double screen = 16;
}

/// Corner radii. Buttons, pills and
/// capsules are fully round.
abstract final class Radii {
  /// Tiles, cards, bottom sheets, dialogs.
  static const double card = 26;

  /// Rows that stand alone: a setting, a maintenance entry.
  static const double row = 22;

  /// Rounded squares behind an icon, for a size of 36.
  static const double iconSquare = 12;

  /// Fields and chips.
  static const double field = 12;
}
