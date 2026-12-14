import 'package:material_ui/material_ui.dart';

/// Every colour the design file defines, named as the design names it.
///
/// The values are transcribed from the Figma file rather than derived from a
/// seed: a generated tonal palette drifts from what the designer approved, and
/// a reviewer comparing a screen against the file has to be able to match the
/// hex exactly. Nothing here is computed, so nothing here can drift.
///
/// The design defines no dark palette. Until one exists, do not invent tones
/// for it: see [AppTheme.dark].
abstract final class AppColors {
  // ---------------------------------------------------------------------
  // Surfaces
  // ---------------------------------------------------------------------

  /// Default page background. Warmer than white so white cards read as raised.
  static const Color surfaceApp = Color(0xFFFAF8F5);

  /// Cards, sheets and fields that must sit above [surfaceApp].
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  /// Inert fills: disabled fields, skeleton bases, unselected segments.
  static const Color surfaceGrey = Color(0xFFF3F0EB);

  /// Brand fill, used behind on-dark text only.
  static const Color surfaceBrand = Color(0xFF2D7C77);

  /// Faint brand wash for selected rows and informational blocks.
  static const Color surfaceAccent = Color(0xFFF0FAF9);

  /// Faint secondary wash, paired with [actionSecondary].
  static const Color surfaceSecondaryTint = Color(0xFFFFF3EF);

  /// Overlay behind modal sheets and dialogs.
  static const Color scrim = Color(0x801E1B18);

  // ---------------------------------------------------------------------
  // Text
  // ---------------------------------------------------------------------

  static const Color textPrimary = Color(0xFF0F2B29);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF5F594F);
  static const Color textGrey = Color(0xFF7F786C);
  static const Color textLightGrey = Color(0xFFA9A194);
  static const Color textDisabled = Color(0xFFA9A194);
  static const Color textAccent = Color(0xFF2D7C77);
  static const Color textLink = Color(0xFF2D7C77);
  static const Color textSuccess = Color(0xFF2D6A1A);
  static const Color textWarning = Color(0xFF8A5300);
  static const Color textError = Color(0xFF9C2340);
  static const Color textInfo = Color(0xFF1D5D96);

  /// Reserved for prescription related labels, which the design colours
  /// differently from every other status so they are never mistaken for one.
  static const Color textPrescription = Color(0xFF4B2FA0);

  // ---------------------------------------------------------------------
  // Borders
  // ---------------------------------------------------------------------

  static const Color borderDefault = Color(0xFFE7E2DA);
  static const Color borderStrong = Color(0xFFD4CDC2);
  static const Color borderBrand = Color(0xFF2D7C77);

  // ---------------------------------------------------------------------
  // Icons
  // ---------------------------------------------------------------------
  //
  // Icon colours are a separate ramp from text: the design uses a darker
  // neutral for glyphs than for the copy beside them.

  static const Color iconBlack = Color(0xFF1E1B18);
  static const Color iconWhite = Color(0xFFFFFFFF);
  static const Color iconGrey = Color(0xFF5F594F);
  static const Color iconLightGrey = Color(0xFFA9A194);
  static const Color iconAccent = Color(0xFF2D7C77);
  static const Color iconSuccess = Color(0xFF4A9A2F);
  static const Color iconWarning = Color(0xFFE8A317);
  static const Color iconError = Color(0xFFD43D5A);

  // ---------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------

  static const Color actionPrimary = Color(0xFF2D7C77);

  /// Pressed and hovered wash for a primary action on a light surface.
  static const Color actionPrimaryTint = Color(0xFFDAF2F0);

  static const Color actionSecondary = Color(0xFFC94A29);

  // ---------------------------------------------------------------------
  // Status families
  // ---------------------------------------------------------------------
  //
  // Each family is base (the glyph or bar), background (the pill fill) and
  // border. They are grouped into `StatusPalette` values by
  // `AppColorsExtension`; the raw tokens stay here so a one-off use does not
  // have to go through the theme.

  static const Color statusSuccessBase = Color(0xFF4A9A2F);
  static const Color statusSuccessBackground = Color(0xFFEDF7E8);
  static const Color statusSuccessBorder = Color(0xFFC6E5B8);

  static const Color statusWarningBase = Color(0xFFE8A317);
  static const Color statusWarningBackground = Color(0xFFFFF5DC);
  static const Color statusWarningBorder = Color(0xFFFFE19A);

  static const Color statusErrorBase = Color(0xFFD43D5A);
  static const Color statusErrorBackground = Color(0xFFFDECEF);
  static const Color statusErrorBorder = Color(0xFFF7C2CC);

  static const Color statusInfoBase = Color(0xFF3A8FD1);
  static const Color statusInfoBackground = Color(0xFFE8F3FB);
  static const Color statusInfoBorder = Color(0xFFB9D9F2);

  static const Color statusPrescriptionBase = Color(0xFF7C5CD6);
  static const Color statusPrescriptionBackground = Color(0xFFF1ECFC);

  /// The design gives the prescription family no distinct border: the pill is
  /// borderless, so the background is reused rather than a tone invented.
  static const Color statusPrescriptionBorder = Color(0xFFF1ECFC);

  // ---------------------------------------------------------------------
  // Primitives
  // ---------------------------------------------------------------------
  //
  // Raw ramp steps the design references directly in a few places. Prefer a
  // semantic token above; reach for these only when the design does.

  static const Color primary700 = Color(0xFF2D7C77);
  static const Color primary200 = Color(0xFFB8E6E3);
  static const Color secondary600 = Color(0xFFC94A29);
  static const Color neutral50 = Color(0xFFFAF8F5);
  static const Color neutral200 = Color(0xFFE7E2DA);
  static const Color stone = Color(0xFF343330);

  // ---------------------------------------------------------------------
  // Derived, not from the design file
  // ---------------------------------------------------------------------

  /// Base of a loading skeleton. Reuses the inert grey so a skeleton reads as
  /// an empty field rather than as content.
  static const Color shimmerBase = surfaceGrey;

  /// Highlight that sweeps across a skeleton.
  static const Color shimmerHighlight = Color(0xFFFAF8F5);

  /// Transparent, for a widget that must occupy space without painting.
  static const Color transparent = Color(0x00000000);
}
