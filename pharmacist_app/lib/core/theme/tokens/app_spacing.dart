/// The spacing scale, in logical pixels, as the design file defines it.
///
/// A fixed scale is the only thing that keeps two screens built by two people
/// looking like one product. Reach for the nearest step rather than adding a
/// value: if nothing fits, the design is the thing to question.
abstract final class AppSpacing {
  static const double none = 0;
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double xxxxl = 48;
  static const double xxxxxl = 64;

  /// Horizontal page margin on a phone. Every screen uses this, so a page
  /// built without [AppScaffold] still has to apply it.
  static const double screenHorizontalPhone = 16;

  /// Horizontal page margin from the tablet breakpoint up.
  static const double screenHorizontalTablet = 32;

  /// Width of the design canvas. Kept so a measurement taken from the file can
  /// be checked against the layout it was taken from.
  static const double designCanvasWidth = 375;

  /// Content width inside the canvas: 375 less the 16 margin on either side.
  static const double designContentWidth = 343;
}
