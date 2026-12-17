import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/warehouse_details_page.dart';
import 'package:pharmacist_app/features/warehouse/warehouse_module.dart';

import '../../support/test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadAppFonts);

  setUp(() async {
    await resetDependencies();
    registerWarehouseModule();
  });

  tearDown(() async {
    await resetDependencies();
  });

  Future<void> pumpAt(
    WidgetTester tester,
    double width, {
    double textScale = 1,
    Locale locale = AppLocalizationConfig.arabic,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 2400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        WarehouseDetailsPage(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          onRequestCredit: () async {},
        ),
        locale: locale,
        textScaleFactor: textScale,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<bool> badgeBesideTitle(WidgetTester tester) async {
    final l10n = await loadLocalizations(AppLocalizationConfig.arabic);
    final titleRect = tester.getRect(find.text(l10n.creditCardTitle));
    final pillRect = tester.getRect(find.byType(AppStatusPill).first);
    return (pillRect.center.dy - titleRect.center.dy).abs() < 8;
  }

  testWidgets('credit badge beside its title at 360', (tester) async {
    await pumpAt(tester, 360);

    expect(await badgeBesideTitle(tester), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('credit badge beside its title at 375', (tester) async {
    await pumpAt(tester, 375);

    expect(await badgeBesideTitle(tester), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('badge drops without overflow at 320 and scale 1.3', (
    tester,
  ) async {
    await pumpAt(tester, 320, textScale: 1.3);

    expect(await badgeBesideTitle(tester), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at 360 and scale 1.3', (tester) async {
    await pumpAt(tester, 360, textScale: 1.3);

    expect(tester.takeException(), isNull);
  });

  testWidgets('english credit badge is not truncated at 375', (tester) async {
    await pumpAt(tester, 375, locale: AppLocalizationConfig.english);

    final l10n = await loadLocalizations(AppLocalizationConfig.english);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text(l10n.creditNotActivatedForPharmacy),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.takeException(), isNull);
  });
}
