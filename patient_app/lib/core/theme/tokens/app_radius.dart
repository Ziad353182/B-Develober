import 'package:material_ui/material_ui.dart';

/// Corner radii, in logical pixels, as the design file defines them.
///
/// The named constants carry the role the design gives each step, so a new
/// component inherits the right corner without a second opinion: buttons are
/// [lg], fields [sm], cards and sheets [md], pills [full].
abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;

  /// Large enough to round any height the design uses into a capsule.
  static const double full = 999;

  static const Radius radiusXs = Radius.circular(xs);
  static const Radius radiusSm = Radius.circular(sm);
  static const Radius radiusMd = Radius.circular(md);
  static const Radius radiusLg = Radius.circular(lg);
  static const Radius radiusFull = Radius.circular(full);

  static const BorderRadius allXs = BorderRadius.all(radiusXs);
  static const BorderRadius allSm = BorderRadius.all(radiusSm);
  static const BorderRadius allMd = BorderRadius.all(radiusMd);
  static const BorderRadius allLg = BorderRadius.all(radiusLg);
  static const BorderRadius allFull = BorderRadius.all(radiusFull);

  /// A bottom sheet is rounded at the top only; its bottom edge is the screen.
  static const BorderRadius sheetTop = BorderRadius.vertical(top: radiusMd);

  // Role aliases. Use these at a call site so a later change to the design's
  // button radius is one edit here, not a search across the widget library.

  /// Buttons, in every size.
  static const BorderRadius button = allLg;

  /// Text, select and search fields.
  ///
  /// The design's Input component rounds to 24, which on its 42 pt box reads
  /// as a capsule. Transcribed from the pharmacist register screens; if the
  /// Design System file ever disagrees, it wins and this is the one edit.
  static const BorderRadius field = allLg;

  /// Cards and sheets.
  static const BorderRadius card = allMd;

  /// Status pills and chips.
  static const BorderRadius pill = allFull;
}
