import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/warehouse/data/warehouse_test_images.dart';

import '../../support/test_harness.dart';

void main() {
  group('AppNetworkImage', () {
    testWidgets('renders an asset:// url from the bundle', (tester) async {
      await tester.pumpWidget(
        testHarness(
          const AppNetworkImage(
            url: WarehouseTestImages.promo01,
            width: 300,
            height: 140,
            semanticLabel: 'Test banner',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<AssetImage>());
      expect(
        (image.image as AssetImage).assetName,
        'assets/test_images/test_promo_01.png',
      );
      expect(image.width, 300);
      expect(image.height, 140);
      expect(image.semanticLabel, 'Test banner');
      expect(image.excludeFromSemantics, isFalse);
      expect(findAppIcon(AppIcons.gallery), findsNothing);
    });

    testWidgets('a null url renders the placeholder and its label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final l10n = await loadLocalizations(const Locale('ar'));

      await tester.pumpWidget(
        testHarness(
          const AppNetworkImage(
            url: null,
            width: 120,
            height: 84,
            semanticLabel: 'Prescription',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsNothing);
      expect(findAppIcon(AppIcons.gallery), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.imageUnavailable), findsOneWidget);
      semantics.dispose();
    });
  });
}
