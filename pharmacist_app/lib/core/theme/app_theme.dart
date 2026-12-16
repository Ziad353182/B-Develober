import 'package:material_ui/material_ui.dart';

import 'app_status_colors.dart';
import 'tokens/tokens.dart';

/// Builds the application's [ThemeData] from the design tokens.
///
/// The scheme is written out rather than generated from a seed. A generated
/// palette is convenient and wrong here: the design file names each colour, a
/// reviewer checks a screen against those names, and
/// `ColorScheme.fromSeed` would quietly substitute tones nobody approved.
///
/// Component themes are set for every Material widget the app does not wrap in
/// its own component, so a stray `Card` or `TextField` still looks like the
/// product.
abstract final class AppTheme {
  static ThemeData get light => _build();

  /// The design defines no dark palette, so there is nothing to build one
  /// from. Returning the light theme keeps a device set to dark from rendering
  /// unapproved colours; inventing a dark ramp here would ship a second,
  /// unreviewed design. Replace this once the file has dark tokens.
  static ThemeData get dark => _build();

  static ThemeData _build() {
    final colorScheme = _colorScheme();
    final appColors = AppColorsExtension.light();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: AppColors.surfaceApp,
      canvasColor: AppColors.surfaceApp,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      extensions: <ThemeExtension<Object?>>[appColors],

      // The design's own ripple is a tint change, not a spreading circle.
      splashFactory: InkSparkle.splashFactory,

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surfaceApp,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: AppDimensions.mobileHeaderHeight,
        titleTextStyle: AppTypography.subtitleLarge,
        iconTheme: IconThemeData(
          color: AppColors.iconBlack,
          size: AppDimensions.iconMd,
        ),
      ),

      cardTheme: const CardThemeData(
        color: AppColors.surfaceWhite,
        surfaceTintColor: AppColors.transparent,
        // Elevation is painted by the component with the design's own shadow,
        // because Material's elevation overlay tints the surface as well.
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: AppBorders.side,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceWhite,
        isDense: true,
        // 12 on every side, which is what gives the box its 42 pt height.
        contentPadding: const EdgeInsets.all(AppSpacing.sm),
        hintStyle: AppTypography.captionRegular.copyWith(
          color: AppColors.textGrey,
        ),
        labelStyle: AppTypography.labelMedium,
        errorStyle: AppTypography.captionRegular.copyWith(
          color: AppColors.textError,
        ),
        // Errors are reported under the field by the component, which keeps the
        // 72 pt block height predictable; two lines would push a form around.
        errorMaxLines: 2,
        border: const OutlineInputBorder(
          borderRadius: AppRadius.field,
          borderSide: AppBorders.sideField,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.field,
          borderSide: AppBorders.sideField,
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.field,
          borderSide: AppBorders.sideBrand,
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.field,
          borderSide: AppBorders.sideError,
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.field,
          borderSide: AppBorders.sideError,
        ),
        disabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.field,
          borderSide: AppBorders.sideField,
        ),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceWhite,
        surfaceTintColor: AppColors.transparent,
        modalBackgroundColor: AppColors.surfaceWhite,
        modalBarrierColor: AppColors.scrim,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: AppColors.borderStrong,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      ),

      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surfaceWhite,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        barrierColor: AppColors.scrim,
        titleTextStyle: AppTypography.subtitleLarge,
        contentTextStyle: AppTypography.bodyRegular,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
        insetPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.stone,
        contentTextStyle: AppTypography.bodyRegular.copyWith(
          color: AppColors.textOnDark,
        ),
        actionTextColor: AppColors.primary200,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.allSm),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.borderDefault,
        thickness: AppDimensions.dividerThickness,
        space: AppDimensions.dividerThickness,
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.surfaceGrey;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.actionPrimary;
          }
          return AppColors.surfaceWhite;
        }),
        checkColor: const WidgetStatePropertyAll<Color>(AppColors.iconWhite),
        // The design outlines an unchecked box in the brand colour.
        side: AppBorders.sideCheckbox,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.allXs),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.borderStrong;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.actionPrimary;
          }
          return AppColors.borderStrong;
        }),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll<Color>(AppColors.surfaceWhite),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.surfaceGrey;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.actionPrimary;
          }
          return AppColors.borderStrong;
        }),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          AppColors.transparent,
        ),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.actionPrimary,
        linearTrackColor: AppColors.surfaceGrey,
        circularTrackColor: AppColors.transparent,
      ),

      listTileTheme: const ListTileThemeData(
        tileColor: AppColors.surfaceWhite,
        iconColor: AppColors.iconGrey,
        textColor: AppColors.textPrimary,
        titleTextStyle: AppTypography.subtitle,
        subtitleTextStyle: AppTypography.captionRegular,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        minVerticalPadding: AppSpacing.xs,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),

      iconTheme: const IconThemeData(
        color: AppColors.iconBlack,
        size: AppDimensions.iconMd,
      ),
    );
  }

  /// Maps the design's tokens onto Material's slots.
  ///
  /// Where the design has no equivalent of a Material slot the nearest token is
  /// used rather than a new colour: a widget reading `onSurfaceVariant` should
  /// land on a grey the designer chose, not on one this file made up.
  static ColorScheme _colorScheme() => const ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.actionPrimary,
    onPrimary: AppColors.textOnDark,
    primaryContainer: AppColors.actionPrimaryTint,
    onPrimaryContainer: AppColors.textPrimary,
    secondary: AppColors.actionSecondary,
    onSecondary: AppColors.textOnDark,
    secondaryContainer: AppColors.surfaceSecondaryTint,
    onSecondaryContainer: AppColors.textPrimary,
    tertiary: AppColors.statusPrescriptionBase,
    onTertiary: AppColors.textOnDark,
    tertiaryContainer: AppColors.statusPrescriptionBackground,
    onTertiaryContainer: AppColors.textPrescription,
    error: AppColors.statusErrorBase,
    onError: AppColors.textOnDark,
    errorContainer: AppColors.statusErrorBackground,
    onErrorContainer: AppColors.textError,
    surface: AppColors.surfaceWhite,
    onSurface: AppColors.textPrimary,
    surfaceContainerLowest: AppColors.surfaceWhite,
    surfaceContainerLow: AppColors.surfaceApp,
    surfaceContainer: AppColors.surfaceApp,
    surfaceContainerHigh: AppColors.surfaceGrey,
    surfaceContainerHighest: AppColors.surfaceGrey,
    onSurfaceVariant: AppColors.textSecondary,
    outline: AppColors.borderStrong,
    outlineVariant: AppColors.borderDefault,
    shadow: AppColors.iconBlack,
    scrim: AppColors.iconBlack,
    inverseSurface: AppColors.stone,
    onInverseSurface: AppColors.textOnDark,
    inversePrimary: AppColors.primary200,
  );
}
