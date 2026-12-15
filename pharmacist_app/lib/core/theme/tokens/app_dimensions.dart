/// Component sizes measured from the design file.
///
/// These are the numbers a component must hit to match the file. They live
/// apart from [AppSpacing] because they are not a scale: a button is 48 tall
/// because the design says so, not because 48 is a step anyone may reach for.
abstract final class AppDimensions {
  // Buttons -------------------------------------------------------------

  static const double buttonHeightLarge = 48;
  static const double buttonHeightMedium = 40;
  static const double buttonHeightSmall = 32;
  static const double buttonHeightTiny = 26;

  /// Horizontal padding inside a button, at every size.
  static const double buttonHorizontalPadding = 20;

  // Fields ---------------------------------------------------------------

  /// Height of the input box itself, label and error excluded.
  static const double fieldHeight = 48;

  /// Height of a labelled field as a block: label, gap and box. A form that
  /// reserves this per row keeps its rhythm when one field grows an error.
  static const double labelledFieldHeight = 72;

  static const double searchFieldHeight = 48;

  // Chrome ---------------------------------------------------------------

  /// The design's own header, which is shorter than Material's default app bar.
  static const double mobileHeaderHeight = 44;

  /// The painted tile of an icon button.
  static const double iconButtonSize = 44;

  /// Smallest tap target the app ships. A 44 tile is padded out to this: the
  /// design draws the box, the platform guidelines decide what the finger gets.
  static const double minTapTarget = 48;

  // Indicators -----------------------------------------------------------

  static const double statusPillHeight = 28;
  static const double chipHeight = 26;
  static const double pageDotSize = 8;

  // Lines ----------------------------------------------------------------

  static const double dividerThickness = 1;

  /// Border of a focused or emphasised control.
  static const double emphasisBorderWidth = 2;

  // Icons ----------------------------------------------------------------

  static const double iconXs = 16;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 28;

  /// Painted size of the header back ring. 38 is an owner visual choice on
  /// device; the reference ring measured 44.
  static const double headerBackTileSize = 38;

  /// Box for the header back caret: the drawn glyph is 15 tall, and the
  /// caret's own extent is 176 of its 256 box, so 22 of box lands the glyph
  /// on 15 (8 wide).
  static const double headerBackIconSize = 22;

  /// Illustration-scale glyph, used by empty and error states.
  static const double iconXl = 48;

  // Breakpoints ----------------------------------------------------------
  //
  // Compared against the shortest side, so a phone held sideways stays a
  // phone: a rotated handset has a tablet's width but none of its room.

  static const double tabletBreakpoint = 600;
  static const double wideBreakpoint = 905;

  /// Widest the content column grows on a tablet. Beyond this a line of Arabic
  /// becomes hard to track back to the start of the next one.
  static const double tabletContentMaxWidth = 640;
}
