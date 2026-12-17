import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/credit_request_page.dart';
import 'package:pharmacist_app/features/warehouse/warehouse_module.dart';

import '../../../support/test_harness.dart';

/// A warehouse repository that fails the first credit send.
final class _FakeWarehouseRepository implements WarehouseRepository {
  _FakeWarehouseRepository({
    required this.warehouse,
    this.failuresBeforeSuccess = 0,
  });

  final Warehouse warehouse;
  int failuresBeforeSuccess;

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    return Success(
      WarehouseDetails(
        warehouse: warehouse,
        products: const <WarehouseProduct>[],
      ),
    );
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async {
    return const Success(<WarehouseProduct>[]);
  }

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async {
    if (failuresBeforeSuccess > 0) {
      failuresBeforeSuccess -= 1;
      return const FailureResult(
        Failure.unexpected(debugMessage: 'fake failure'),
      );
    }
    return Success(request);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadAppFonts);

  const surface = Size(375, 812);

  Finder buttonWith(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(AppButton));

  Finder illustration(String asset) => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == asset,
  );

  void expectGap(
    WidgetTester tester,
    Finder above,
    Finder below,
    double expected,
    String label,
  ) {
    final gap = tester.getRect(below).top - tester.getRect(above).bottom;
    expect(gap, closeTo(expected, 0.6), reason: label);
  }

  Future<void> pumpCreditPage(WidgetTester tester, String warehouseId) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = surface;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testHarness(
        CreditRequestPage(warehouseId: warehouseId, onBackToPayment: () {}),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('credit success shows existing 200x158 illustration', (
    tester,
  ) async {
    final l10n = await loadLocalizations(AppLocalizationConfig.arabic);
    await resetDependencies();
    registerWarehouseModule();
    addTearDown(resetDependencies);

    await pumpCreditPage(tester, MockWarehouseRepository.primaryWarehouseId);
    final send = find.text(l10n.sendCreditRequestAction);
    await tester.ensureVisible(send.first);
    await tester.pumpAndSettle();
    await tester.tap(send.first);
    await tester.pumpAndSettle();

    expect(find.text(l10n.creditRequestSuccessTitle), findsOneWidget);

    final art = illustration(AppImages.creditRequestSuccess);
    expect(art, findsOneWidget, reason: 'credit success illustration');
    expect(tester.getSize(art), const Size(200, 158));
    expect(
      find.ancestor(of: art, matching: find.byType(ExcludeSemantics)),
      findsWidgets,
      reason: 'illustration must be decorative for screen readers',
    );

    final title = find.text(l10n.creditRequestSuccessTitle);
    final message = find.text(l10n.creditRequestSuccessMessage);
    final primary = buttonWith(l10n.creditBackToPaymentAction);

    expectGap(tester, art, title, 16, 'illustration to title');
    expectGap(tester, title, message, 12, 'title to message');
    expectGap(tester, message, primary, 64, 'message to primary');
  });

  testWidgets('credit failure shows existing 200x158 illustration', (
    tester,
  ) async {
    final l10n = await loadLocalizations(AppLocalizationConfig.arabic);
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(
      _FakeWarehouseRepository(
        warehouse: const Warehouse(
          id: 'wh-fail',
          name: 'Temporary failure warehouse',
          distanceKm: 3,
          coversArea: 'Giza',
          creditStatus: CreditStatus.notActivated,
        ),
        failuresBeforeSuccess: 1,
      ),
    );
    registerWarehouseModule();
    addTearDown(resetDependencies);

    await pumpCreditPage(tester, 'wh-fail');
    final send = find.text(l10n.sendCreditRequestAction);
    await tester.ensureVisible(send.first);
    await tester.pumpAndSettle();
    await tester.tap(send.first);
    await tester.pumpAndSettle();

    expect(find.text(l10n.creditRequestErrorTitle), findsOneWidget);

    final art = illustration(AppImages.creditRequestFailure);
    expect(art, findsOneWidget, reason: 'credit failure illustration');
    expect(tester.getSize(art), const Size(200, 158));
    expect(
      find.ancestor(of: art, matching: find.byType(ExcludeSemantics)),
      findsWidgets,
      reason: 'illustration must be decorative for screen readers',
    );

    final title = find.text(l10n.creditRequestErrorTitle);
    final message = find.text(l10n.creditRequestErrorMessage);
    final primary = buttonWith(l10n.retrySendAction);
    final secondary = buttonWith(l10n.actionCancel);

    expectGap(tester, art, title, 16, 'illustration to title');
    expectGap(tester, title, message, 12, 'title to message');
    expectGap(tester, message, primary, 64, 'message to primary');
    expectGap(tester, primary, secondary, 32, 'primary to secondary');
    expect(
      tester.getSize(secondary).height,
      greaterThanOrEqualTo(48),
      reason: 'secondary tap target',
    );
  });
}
