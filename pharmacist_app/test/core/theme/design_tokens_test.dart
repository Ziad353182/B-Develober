import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/theme/app_status_colors.dart';
import 'package:pharmacist_app/core/theme/app_theme.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

void main() {
  group('AppColors', () {
    test('surfaces match the values transcribed from the design file', () {
      // These are the hexes a reviewer checks a screen against. If one changes
      // without the design changing, something derived a colour instead of
      // reading it.
      expect(AppColors.surfaceApp, const Color(0xFFFAF8F5));
      expect(AppColors.surfaceWhite, const Color(0xFFFFFFFF));
      expect(AppColors.surfaceBrand, const Color(0xFF2D7C77));
      expect(AppColors.textPrimary, const Color(0xFF0F2B29));
      expect(AppColors.actionPrimary, const Color(0xFF2D7C77));
      expect(AppColors.borderDefault, const Color(0xFFE7E2DA));
    });

    test('the status families are five distinct bases', () {
      final bases = <Color>{
        AppColors.statusSuccessBase,
        AppColors.statusWarningBase,
        AppColors.statusErrorBase,
        AppColors.statusInfoBase,
        AppColors.statusPrescriptionBase,
      };

      expect(bases.length, 5);
    });
  });

  group('AppTypography', () {
    test('every style uses the bundled family', () {
      final styles = <TextStyle>[
        AppTypography.pageTitle,
        AppTypography.sectionHeading,
        AppTypography.subtitleLarge,
        AppTypography.subtitle,
        AppTypography.bodyRegular,
        AppTypography.labelRegular,
        AppTypography.captionRegular,
        AppTypography.buttonLarge,
      ];

      for (final style in styles) {
        expect(style.fontFamily, AppTypography.fontFamily);
      }
    });

    test('every weight is one the four bundled files provide', () {
      // Anything else is synthesised by the engine, which on Arabic looks like
      // a different typeface.
      final bundled = <FontWeight>{
        AppFontWeight.regular,
        AppFontWeight.medium,
        AppFontWeight.semiBold,
        AppFontWeight.bold,
      };

      final styles = <TextStyle>[
        AppTypography.pageTitle,
        AppTypography.bodyMedium,
        AppTypography.bodySemiBold,
        AppTypography.bodyBold,
        AppTypography.labelMedium,
        AppTypography.captionXxSmallMedium,
      ];

      for (final style in styles) {
        expect(bundled, contains(style.fontWeight));
      }
    });

    test('line heights are the design ratios', () {
      // pageTitle is 24/36 in the file.
      expect(AppTypography.pageTitle.fontSize, 24);
      expect(AppTypography.pageTitle.height, closeTo(36 / 24, 0.0001));

      // bodyRegular is 13/20.
      expect(AppTypography.bodyRegular.fontSize, 13);
      expect(AppTypography.bodyRegular.height, closeTo(20 / 13, 0.0001));
    });

    test('the text theme is built from the design styles', () {
      expect(AppTypography.textTheme.titleLarge, AppTypography.subtitleLarge);
      expect(AppTypography.textTheme.bodyMedium, AppTypography.bodyRegular);
    });
  });

  group('AppSpacing and AppRadius', () {
    test('the spacing scale is the design scale', () {
      expect(AppSpacing.xxs, 4);
      expect(AppSpacing.xs, 8);
      expect(AppSpacing.sm, 12);
      expect(AppSpacing.md, 16);
      expect(AppSpacing.lg, 20);
      expect(AppSpacing.xl, 24);
    });

    test('role aliases point at the design radii', () {
      expect(AppRadius.button, AppRadius.allLg);
      expect(AppRadius.field, AppRadius.allSm);
      expect(AppRadius.card, AppRadius.allMd);
      expect(AppRadius.pill, AppRadius.allFull);
    });
  });

  group('AppShadows', () {
    test('the card shadow is the design elevation', () {
      final shadow = AppShadows.card.single;

      expect(shadow.color, const Color(0x0F1E1B18));
      expect(shadow.offset, const Offset(0, 1));
      expect(shadow.blurRadius, 2);
      expect(shadow.spreadRadius, 0);
    });
  });

  group('AppTheme', () {
    test('registers the colour extension', () {
      // Without this every widget reading `context.appColors` falls back, and
      // a status pill renders in the wrong family.
      final extension = AppTheme.light.extension<AppColorsExtension>();

      expect(extension, isNotNull);
      expect(extension!.success.base, AppColors.statusSuccessBase);
      expect(extension.prescription.base, AppColors.statusPrescriptionBase);
    });

    test('the page background is the design surface, not Material white', () {
      expect(AppTheme.light.scaffoldBackgroundColor, AppColors.surfaceApp);
    });

    test('uses the bundled font family', () {
      expect(
        AppTheme.light.textTheme.bodyMedium?.fontFamily,
        AppTypography.fontFamily,
      );
    });

    test('dark returns the light theme, because the design has no dark', () {
      // Asserted so that adding a real dark palette has to change this test
      // deliberately rather than silently.
      expect(
        AppTheme.dark.scaffoldBackgroundColor,
        AppTheme.light.scaffoldBackgroundColor,
      );
      expect(AppTheme.dark.brightness, Brightness.light);
    });

    test('the colour scheme is the design palette, not a generated one', () {
      final scheme = AppTheme.light.colorScheme;

      expect(scheme.primary, AppColors.actionPrimary);
      expect(scheme.onPrimary, AppColors.textOnDark);
      expect(scheme.error, AppColors.statusErrorBase);
    });
  });

  group('StatusPalette', () {
    test('lerps every channel', () {
      const from = StatusPalette(
        base: Color(0xFF000000),
        background: Color(0xFF000000),
        border: Color(0xFF000000),
        foreground: Color(0xFF000000),
      );
      const to = StatusPalette(
        base: Color(0xFFFFFFFF),
        background: Color(0xFFFFFFFF),
        border: Color(0xFFFFFFFF),
        foreground: Color(0xFFFFFFFF),
      );

      final halfway = StatusPalette.lerp(from, to, 1);

      expect(halfway, to);
    });
  });
}
