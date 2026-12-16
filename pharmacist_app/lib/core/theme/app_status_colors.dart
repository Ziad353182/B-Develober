import 'package:material_ui/material_ui.dart';

import 'tokens/tokens.dart';

/// The four colours a status needs, kept together.
///
/// A status is never one colour: the pill has a fill, a border, a glyph and
/// the text on it, and picking three of the four by hand is how a warning pill
/// ends up with an error border. Passing one [StatusPalette] makes that
/// impossible.
@immutable
class StatusPalette {
  const StatusPalette({
    required this.base,
    required this.background,
    required this.border,
    required this.foreground,
  });

  /// The glyph, the bar, and anything that must carry the status on its own.
  final Color base;

  /// Fill of the pill or the banner.
  final Color background;

  /// Outline of the pill or the banner.
  final Color border;

  /// Text sitting on [background]. A separate, darker tone than [base]:
  /// the design's warning yellow is legible as an icon and not as a sentence.
  final Color foreground;

  StatusPalette copyWith({
    Color? base,
    Color? background,
    Color? border,
    Color? foreground,
  }) => StatusPalette(
    base: base ?? this.base,
    background: background ?? this.background,
    border: border ?? this.border,
    foreground: foreground ?? this.foreground,
  );

  /// Interpolates two palettes, so a [ThemeExtension] carrying them can be
  /// animated between themes without a visible jump.
  static StatusPalette lerp(StatusPalette a, StatusPalette b, double t) =>
      StatusPalette(
        base: Color.lerp(a.base, b.base, t)!,
        background: Color.lerp(a.background, b.background, t)!,
        border: Color.lerp(a.border, b.border, t)!,
        foreground: Color.lerp(a.foreground, b.foreground, t)!,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatusPalette &&
          other.base == base &&
          other.background == background &&
          other.border == border &&
          other.foreground == foreground;

  @override
  int get hashCode => Object.hash(base, background, border, foreground);
}

/// The colours the design defines that [ColorScheme] has no slot for.
///
/// Material's scheme covers a primary, a surface and an error and stops. This
/// product needs five status families, three neutral text tones, two border
/// weights and a skeleton, and none of them is `colorScheme.secondary` in
/// disguise. Carrying them as a [ThemeExtension] keeps them reachable through
/// `Theme.of` — so a widget deep in a tree needs no import of the token files
/// — and keeps one definition for both themes.
///
/// Read it through `context.appColors` rather than reaching for
/// `Theme.of(context).extension` at a call site.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.prescription,
    required this.surfaceApp,
    required this.surfaceWhite,
    required this.surfaceGrey,
    required this.surfaceBrand,
    required this.surfaceAccent,
    required this.surfaceSecondaryTint,
    required this.textPrimary,
    required this.textSecondary,
    required this.textGrey,
    required this.textLightGrey,
    required this.textDisabled,
    required this.textOnDark,
    required this.textAccent,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderBrand,
    required this.iconBlack,
    required this.iconGrey,
    required this.iconLightGrey,
    required this.iconAccent,
    required this.actionPrimary,
    required this.actionSecondary,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  /// The values transcribed from the design file.
  factory AppColorsExtension.light() => const AppColorsExtension(
    success: StatusPalette(
      base: AppColors.statusSuccessBase,
      background: AppColors.statusSuccessBackground,
      border: AppColors.statusSuccessBorder,
      foreground: AppColors.textSuccess,
    ),
    warning: StatusPalette(
      base: AppColors.statusWarningBase,
      background: AppColors.statusWarningBackground,
      border: AppColors.statusWarningBorder,
      foreground: AppColors.textWarning,
    ),
    error: StatusPalette(
      base: AppColors.statusErrorBase,
      background: AppColors.statusErrorBackground,
      border: AppColors.statusErrorBorder,
      foreground: AppColors.textError,
    ),
    info: StatusPalette(
      base: AppColors.statusInfoBase,
      background: AppColors.statusInfoBackground,
      border: AppColors.statusInfoBorder,
      foreground: AppColors.textInfo,
    ),
    prescription: StatusPalette(
      base: AppColors.statusPrescriptionBase,
      background: AppColors.statusPrescriptionBackground,
      border: AppColors.statusPrescriptionBorder,
      foreground: AppColors.textPrescription,
    ),
    surfaceApp: AppColors.surfaceApp,
    surfaceWhite: AppColors.surfaceWhite,
    surfaceGrey: AppColors.surfaceGrey,
    surfaceBrand: AppColors.surfaceBrand,
    surfaceAccent: AppColors.surfaceAccent,
    surfaceSecondaryTint: AppColors.surfaceSecondaryTint,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textGrey: AppColors.textGrey,
    textLightGrey: AppColors.textLightGrey,
    textDisabled: AppColors.textDisabled,
    textOnDark: AppColors.textOnDark,
    textAccent: AppColors.textAccent,
    borderDefault: AppColors.borderDefault,
    borderStrong: AppColors.borderStrong,
    borderBrand: AppColors.borderBrand,
    iconBlack: AppColors.iconBlack,
    iconGrey: AppColors.iconGrey,
    iconLightGrey: AppColors.iconLightGrey,
    iconAccent: AppColors.iconAccent,
    actionPrimary: AppColors.actionPrimary,
    actionSecondary: AppColors.actionSecondary,
    shimmerBase: AppColors.shimmerBase,
    shimmerHighlight: AppColors.shimmerHighlight,
  );

  final StatusPalette success;
  final StatusPalette warning;
  final StatusPalette error;
  final StatusPalette info;

  /// Prescription related state, which the design deliberately keeps outside
  /// the success/warning/error ramp: a prescription being present is neither
  /// good news nor bad.
  final StatusPalette prescription;

  final Color surfaceApp;
  final Color surfaceWhite;
  final Color surfaceGrey;
  final Color surfaceBrand;
  final Color surfaceAccent;
  final Color surfaceSecondaryTint;

  final Color textPrimary;
  final Color textSecondary;
  final Color textGrey;
  final Color textLightGrey;
  final Color textDisabled;
  final Color textOnDark;

  /// Text in the brand colour: a link, or the label of an outline button.
  final Color textAccent;

  final Color borderDefault;
  final Color borderStrong;
  final Color borderBrand;

  final Color iconBlack;
  final Color iconGrey;
  final Color iconLightGrey;
  final Color iconAccent;

  /// The brand fill behind a primary action.
  final Color actionPrimary;

  /// The secondary action's terracotta. Not an error: the design uses it for
  /// emphasis, and colouring it as a failure would misread the screen.
  final Color actionSecondary;

  final Color shimmerBase;
  final Color shimmerHighlight;

  @override
  AppColorsExtension copyWith({
    StatusPalette? success,
    StatusPalette? warning,
    StatusPalette? error,
    StatusPalette? info,
    StatusPalette? prescription,
    Color? surfaceApp,
    Color? surfaceWhite,
    Color? surfaceGrey,
    Color? surfaceBrand,
    Color? surfaceAccent,
    Color? surfaceSecondaryTint,
    Color? textPrimary,
    Color? textSecondary,
    Color? textGrey,
    Color? textLightGrey,
    Color? textDisabled,
    Color? textOnDark,
    Color? textAccent,
    Color? borderDefault,
    Color? borderStrong,
    Color? borderBrand,
    Color? iconBlack,
    Color? iconGrey,
    Color? iconLightGrey,
    Color? iconAccent,
    Color? actionPrimary,
    Color? actionSecondary,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) => AppColorsExtension(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    info: info ?? this.info,
    prescription: prescription ?? this.prescription,
    surfaceApp: surfaceApp ?? this.surfaceApp,
    surfaceWhite: surfaceWhite ?? this.surfaceWhite,
    surfaceGrey: surfaceGrey ?? this.surfaceGrey,
    surfaceBrand: surfaceBrand ?? this.surfaceBrand,
    surfaceAccent: surfaceAccent ?? this.surfaceAccent,
    surfaceSecondaryTint: surfaceSecondaryTint ?? this.surfaceSecondaryTint,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textGrey: textGrey ?? this.textGrey,
    textLightGrey: textLightGrey ?? this.textLightGrey,
    textDisabled: textDisabled ?? this.textDisabled,
    textOnDark: textOnDark ?? this.textOnDark,
    textAccent: textAccent ?? this.textAccent,
    borderDefault: borderDefault ?? this.borderDefault,
    borderStrong: borderStrong ?? this.borderStrong,
    borderBrand: borderBrand ?? this.borderBrand,
    iconBlack: iconBlack ?? this.iconBlack,
    iconGrey: iconGrey ?? this.iconGrey,
    iconLightGrey: iconLightGrey ?? this.iconLightGrey,
    iconAccent: iconAccent ?? this.iconAccent,
    actionPrimary: actionPrimary ?? this.actionPrimary,
    actionSecondary: actionSecondary ?? this.actionSecondary,
    shimmerBase: shimmerBase ?? this.shimmerBase,
    shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
  );

  @override
  AppColorsExtension lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      success: StatusPalette.lerp(success, other.success, t),
      warning: StatusPalette.lerp(warning, other.warning, t),
      error: StatusPalette.lerp(error, other.error, t),
      info: StatusPalette.lerp(info, other.info, t),
      prescription: StatusPalette.lerp(prescription, other.prescription, t),
      surfaceApp: Color.lerp(surfaceApp, other.surfaceApp, t)!,
      surfaceWhite: Color.lerp(surfaceWhite, other.surfaceWhite, t)!,
      surfaceGrey: Color.lerp(surfaceGrey, other.surfaceGrey, t)!,
      surfaceBrand: Color.lerp(surfaceBrand, other.surfaceBrand, t)!,
      surfaceAccent: Color.lerp(surfaceAccent, other.surfaceAccent, t)!,
      surfaceSecondaryTint: Color.lerp(
        surfaceSecondaryTint,
        other.surfaceSecondaryTint,
        t,
      )!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textGrey: Color.lerp(textGrey, other.textGrey, t)!,
      textLightGrey: Color.lerp(textLightGrey, other.textLightGrey, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textOnDark: Color.lerp(textOnDark, other.textOnDark, t)!,
      textAccent: Color.lerp(textAccent, other.textAccent, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      borderBrand: Color.lerp(borderBrand, other.borderBrand, t)!,
      iconBlack: Color.lerp(iconBlack, other.iconBlack, t)!,
      iconGrey: Color.lerp(iconGrey, other.iconGrey, t)!,
      iconLightGrey: Color.lerp(iconLightGrey, other.iconLightGrey, t)!,
      iconAccent: Color.lerp(iconAccent, other.iconAccent, t)!,
      actionPrimary: Color.lerp(actionPrimary, other.actionPrimary, t)!,
      actionSecondary: Color.lerp(actionSecondary, other.actionSecondary, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(
        shimmerHighlight,
        other.shimmerHighlight,
        t,
      )!,
    );
  }
}
