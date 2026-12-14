import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  SvgPicture pictureOf(WidgetTester tester) =>
      tester.widget<SvgPicture>(find.byType(SvgPicture));

  group('renders', () {
    for (final locale in allLocales) {
      testWidgets('in ${locale.languageCode}', (tester) async {
        await tester.pumpWidget(
          testHarness(const AppIcon(AppIcons.order), locale: locale),
        );

        expect(findAppIcon(AppIcons.order), findsOneWidget);
        expect(find.byType(SvgPicture), findsOneWidget);
      });
    }
  });

  testWidgets('sizes to the medium icon by default', (tester) async {
    await tester.pumpWidget(testHarness(const AppIcon(AppIcons.order)));

    final picture = pictureOf(tester);

    expect(picture.height, AppDimensions.iconMd);
    expect(picture.width, AppDimensions.iconMd);
  });

  testWidgets('an explicit size wins over the IconTheme', (tester) async {
    await tester.pumpWidget(
      testHarness(
        const IconTheme(
          data: IconThemeData(size: AppDimensions.iconLg),
          child: AppIcon(AppIcons.order, size: AppDimensions.iconSm),
        ),
      ),
    );

    expect(pictureOf(tester).height, AppDimensions.iconSm);
  });

  testWidgets('falls back to the ambient IconTheme size', (tester) async {
    // So an icon inside a button or an app bar takes that surface's metrics
    // without every call site repeating them.
    await tester.pumpWidget(
      testHarness(
        const IconTheme(
          data: IconThemeData(size: AppDimensions.iconLg),
          child: AppIcon(AppIcons.order),
        ),
      ),
    );

    expect(pictureOf(tester).height, AppDimensions.iconLg);
  });

  group('direction', () {
    testWidgets('a directional glyph mirrors itself', (tester) async {
      await tester.pumpWidget(
        // The harness is Arabic by default; this is the RTL case.
        testHarness(const AppIcon(AppIcons.back)),
      );

      // `matchTextDirection` is what makes the caret point the other way; the
      // mirroring itself happens inside the renderer, so this asserts that the
      // flag reached it and that the ambient direction really is RTL.
      expect(pictureOf(tester).matchTextDirection, isTrue);
      expect(
        Directionality.of(tester.element(find.byType(SvgPicture))),
        TextDirection.rtl,
      );
    });

    testWidgets('the same glyph in English is not mirrored', (tester) async {
      await tester.pumpWidget(
        testHarness(
          const AppIcon(AppIcons.back),
          locale: AppLocalizationConfig.english,
        ),
      );

      expect(pictureOf(tester).matchTextDirection, isTrue);
      expect(
        Directionality.of(tester.element(find.byType(SvgPicture))),
        TextDirection.ltr,
      );
    });

    testWidgets('a glyph that points nowhere is never mirrored', (
      tester,
    ) async {
      // A mirrored camera reads as a rendering fault, not as localisation.
      await tester.pumpWidget(testHarness(const AppIcon(AppIcons.camera)));

      expect(pictureOf(tester).matchTextDirection, isFalse);
    });
  });

  group('semantics', () {
    testWidgets('a decorative icon is invisible to screen readers', (
      tester,
    ) async {
      // It would otherwise be announced alongside the label beside it, which
      // reads the same thing twice.
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(testHarness(const AppIcon(AppIcons.order)));

      // Nothing to announce: no label, and not reported as an image, so a
      // screen reader passes straight over it to the text beside it.
      final semantics = tester.getSemantics(find.byType(AppIcon));

      expect(semantics.label, isEmpty);
      expect(semantics.flagsCollection.isImage, isFalse);

      handle.dispose();
    });

    testWidgets('a labelled icon is announced', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        testHarness(const AppIcon(AppIcons.search, semanticLabel: 'بحث')),
      );

      final semantics = tester.getSemantics(find.byType(AppIcon));

      expect(semantics.label, 'بحث');
      expect(semantics.flagsCollection.isImage, isTrue);

      handle.dispose();
    });
  });
}
