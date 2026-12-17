import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The weights the bundled font ships.
///
/// Only these four are available. Asking for any other weight makes the engine
/// synthesise one, which on Arabic looks like a different typeface, so the
/// constants exist to make the four explicit at every call site.
abstract final class AppFontWeight {
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}

/// The type sizes the design file uses, named as it names them.
abstract final class AppFontSize {
  static const double captionXxSmall = 8;
  static const double captionSmall = 11;
  static const double captionLarge = 12;
  static const double bodyXSmall = 13;
  static const double bodySmall = 14;
  static const double bodyMedium = 16;
  static const double bodyLarge = 18;
  static const double heading = 24;
}

/// Every text style in the design, plus the [TextTheme] built from them.
///
/// Readex Pro is bundled rather than fetched: the first screen the pharmacist
/// sees is Arabic, and a font downloaded at launch means that screen renders
/// in a fallback face, or not at all when the device is offline. The weight is
/// a real file per weight, so nothing is synthesised.
///
/// `height` is the design's line height divided by its font size, written as
/// the division so the two numbers from the file stay visible.
abstract final class AppTypography {
  /// Family name declared in `pubspec.yaml`.
  static const String fontFamily = 'ReadexPro';

  // Headings -------------------------------------------------------------

  /// The title of a page, in the header.
  static const TextStyle pageTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.heading,
    height: 36 / AppFontSize.heading,
    fontWeight: AppFontWeight.bold,
    color: AppColors.textPrimary,
  );

  /// A heading between sections of a page. Its generous line height is what
  /// separates it from the content above, so it needs no extra top padding.
  static const TextStyle sectionHeading = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyMedium,
    height: 32 / AppFontSize.bodyMedium,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  /// Title of a card or a sheet.
  static const TextStyle subtitleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyMedium,
    height: 24 / AppFontSize.bodyMedium,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  /// Title of a list row.
  static const TextStyle subtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodySmall,
    height: 22 / AppFontSize.bodySmall,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  /// The heading a screen opens with, above its own explanatory line: the
  /// register form's title, and the title of a result screen. Same size as
  /// [bodyLargeSemiBold] and two points looser, which is what separates a
  /// heading from a figure in the design.
  static const TextStyle headingSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyLarge,
    height: 26 / AppFontSize.bodyLarge,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  /// The largest body size, used for a figure that must be read at a glance.
  static const TextStyle bodyLargeSemiBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyLarge,
    height: 24 / AppFontSize.bodyLarge,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  // Body -----------------------------------------------------------------

  static const TextStyle bodyRegular = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyXSmall,
    height: 20 / AppFontSize.bodyXSmall,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyXSmall,
    height: 20 / AppFontSize.bodyXSmall,
    fontWeight: AppFontWeight.medium,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySemiBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyXSmall,
    height: 20 / AppFontSize.bodyXSmall,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyXSmall,
    height: 20 / AppFontSize.bodyXSmall,
    fontWeight: AppFontWeight.bold,
    color: AppColors.textPrimary,
  );

  // Labels ---------------------------------------------------------------

  static const TextStyle labelRegular = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodySmall,
    height: 20 / AppFontSize.bodySmall,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodySmall,
    height: 20 / AppFontSize.bodySmall,
    fontWeight: AppFontWeight.medium,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelSemiBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodySmall,
    height: 20 / AppFontSize.bodySmall,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodySmall,
    height: 20 / AppFontSize.bodySmall,
    fontWeight: AppFontWeight.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionLarge,
    height: 16 / AppFontSize.captionLarge,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textPrimary,
  );

  // Captions -------------------------------------------------------------

  static const TextStyle captionRegular = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionLarge,
    height: 18 / AppFontSize.captionLarge,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textSecondary,
  );

  static const TextStyle captionMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionLarge,
    height: 18 / AppFontSize.captionLarge,
    fontWeight: AppFontWeight.medium,
    color: AppColors.textSecondary,
  );

  static const TextStyle captionSemiBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionLarge,
    height: 18 / AppFontSize.captionLarge,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textSecondary,
  );

  static const TextStyle captionSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionSmall,
    height: 16 / AppFontSize.captionSmall,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textSecondary,
  );

  static const TextStyle captionSmallSemiBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionSmall,
    height: 16 / AppFontSize.captionSmall,
    fontWeight: AppFontWeight.semiBold,
    color: AppColors.textSecondary,
  );

  /// The smallest type in the design: a badge count, nothing a sentence goes in.
  static const TextStyle captionXxSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionXxSmall,
    height: 16 / AppFontSize.captionXxSmall,
    fontWeight: AppFontWeight.regular,
    color: AppColors.textSecondary,
  );

  static const TextStyle captionXxSmallMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionXxSmall,
    height: 16 / AppFontSize.captionXxSmall,
    fontWeight: AppFontWeight.medium,
    color: AppColors.textSecondary,
  );

  // Buttons ---------------------------------------------------------------
  //
  // A button's colour is decided by its variant, so these carry none.

  static const TextStyle buttonLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodyMedium,
    height: 20 / AppFontSize.bodyMedium,
    fontWeight: AppFontWeight.semiBold,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.bodySmall,
    height: 20 / AppFontSize.bodySmall,
    fontWeight: AppFontWeight.semiBold,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionLarge,
    height: 16 / AppFontSize.captionLarge,
    fontWeight: AppFontWeight.semiBold,
  );

  static const TextStyle buttonTiny = TextStyle(
    fontFamily: fontFamily,
    fontSize: AppFontSize.captionSmall,
    height: 16 / AppFontSize.captionSmall,
    fontWeight: AppFontWeight.semiBold,
  );

  /// The design's styles mapped onto Material's slots.
  ///
  /// Material widgets the app does not wrap — a dialog title, a snack bar's
  /// label — read from this theme, so the mapping is what keeps them from
  /// falling back to Roboto. Prefer the named styles above in new code: the
  /// slot names say nothing about where a style belongs in this product.
  static const TextTheme textTheme = TextTheme(
    displayLarge: pageTitle,
    displayMedium: pageTitle,
    displaySmall: pageTitle,
    headlineLarge: pageTitle,
    headlineMedium: pageTitle,
    headlineSmall: sectionHeading,
    titleLarge: subtitleLarge,
    titleMedium: subtitleLarge,
    titleSmall: subtitle,
    bodyLarge: bodyLargeSemiBold,
    bodyMedium: bodyRegular,
    bodySmall: captionRegular,
    labelLarge: labelSemiBold,
    labelMedium: labelRegular,
    labelSmall: labelSmall,
  );
}
