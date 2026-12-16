import 'package:flutter/rendering.dart' show RenderBox, RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/credit_request_page.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/warehouse_details_page.dart';
import 'package:pharmacist_app/features/warehouse/warehouse_module.dart';

import 'support/test_harness.dart';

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

  const geometries = <(String, Size)>[
    ('320 portrait', Size(320, 640)),
    ('375 portrait', Size(375, 812)),
    ('430 portrait', Size(430, 932)),
    ('320 landscape', Size(640, 320)),
    ('375 landscape', Size(812, 375)),
    ('430 landscape', Size(932, 430)),
    ('tablet portrait 768', Size(768, 1024)),
    ('tablet landscape 1024', Size(1024, 768)),
    ('wide 1024', Size(1024, 1366)),
  ];
  const scales = <double>[1.0, 1.3];

  var currentScale = 1.0;

  Widget harness(Widget child, {Locale? locale}) => testHarness(
    child,
    locale: locale ?? AppLocalizationConfig.arabic,
    textScaleFactor: currentScale,
    freshApp: true,
  );

  void setCombo(WidgetTester tester, Size size, double scale) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    currentScale = scale;
  }

  void expectClean(WidgetTester tester, String label) {
    expect(tester.takeException(), isNull, reason: label);
  }

  /// Drags the main (tallest) scrollable until [finder] exists and is on
  /// the surface. Built-in `scrollUntilVisible` assumes one Scrollable in
  /// the tree; these pages have more, so it throws before scrolling.
  Future<void> reveal(WidgetTester tester, Finder finder, Size size) async {
    final target = finder.first;
    for (var attempt = 0; attempt < 60; attempt++) {
      await tester.pumpAndSettle();
      // Existence on the parent finder: `.first` throws when the lazy
      // list has not built the target yet.
      if (finder.evaluate().isNotEmpty) {
        final rect = tester.getRect(target);
        if (rect.top >= -1 && rect.bottom <= size.height + 1) {
          return;
        }
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        return;
      }
      final scrollables = find.byType(Scrollable).evaluate().toList();
      if (scrollables.isEmpty) {
        return;
      }
      var best = scrollables.first;
      var bestHeight = -1.0;
      for (final element in scrollables) {
        final box = element.renderObject;
        final height = box is RenderBox ? box.size.height : 0.0;
        if (height > bestHeight) {
          bestHeight = height;
          best = element;
        }
      }
      await tester.drag(
        find.byElementPredicate((element) => element == best),
        const Offset(0, -200),
      );
    }
  }

  Future<void> expectVisible(
    WidgetTester tester,
    Finder finder,
    String label,
    Size size, {
    bool scroll = false,
  }) async {
    if (scroll) {
      await reveal(tester, finder, size);
    }
    expect(finder, findsWidgets, reason: label);
    final rect = tester.getRect(finder.first);
    expect(
      rect.top >= -1 && rect.bottom <= size.height + 1,
      isTrue,
      reason: '$label is off surface at $size: $rect',
    );
    expect(
      rect.left >= -1 && rect.right <= size.width + 1,
      isTrue,
      reason: '$label crosses surface edge at $size: $rect',
    );
  }

  Future<void> useWarehouseMock() async {
    await resetDependencies();
    registerWarehouseModule();
  }

  setUp(() async {
    await resetDependencies();
  });

  tearDown(() async {
    await resetDependencies();
  });
  // Section 7 screen 01: warehouse details with products.
  testWidgets('matrix section7 screen01 warehouse details', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 's7-01 $name scale $scale';
        await useWarehouseMock();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(
            WarehouseDetailsPage(
              warehouseId: MockWarehouseRepository.primaryWarehouseId,
              onRequestCredit: () async {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expectClean(tester, label);
        await expectVisible(tester, find.text('مخزن النور الطبي'), label, size);
        await expectVisible(
          tester,
          find.text('باراسيتامول 500 مجم'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('أضف للسلة').first,
          label,
          size,
          scroll: true,
        );
        expectClean(tester, label);
      }
    }
  });

  // Section 7 screen 02: credit request form.
  testWidgets('matrix section7 screen02 credit form', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 's7-02 $name scale $scale';
        await useWarehouseMock();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(
            CreditRequestPage(
              warehouseId: MockWarehouseRepository.primaryWarehouseId,
              onBackToPayment: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expectClean(tester, label);
        await expectVisible(
          tester,
          find.text('مخزن النور الطبي'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('إرسال طلب التفعيل'),
          label,
          size,
        );
        expectClean(tester, label);
      }
    }
  });

  // Section 7 screen 03: credit request sent.
  testWidgets('matrix section7 screen03 credit sent', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 's7-03 $name scale $scale';
        await useWarehouseMock();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(
            CreditRequestPage(
              warehouseId: MockWarehouseRepository.primaryWarehouseId,
              onBackToPayment: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('إرسال طلب التفعيل'));
        await tester.pumpAndSettle();
        expectClean(tester, label);
        await expectVisible(
          tester,
          find.text('تم إرسال طلب الشراء الآجل'),
          label,
          size,
        );
        await expectVisible(tester, find.text('العودة للدفع'), label, size);
        expectClean(tester, label);
      }
    }
  });

  // Section 7 screen 04: credit send failed.
  testWidgets('matrix section7 screen04 credit failed', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 's7-04 $name scale $scale';
        await resetDependencies();
        serviceLocator.registerSingleton<WarehouseRepository>(
          _FakeWarehouseRepository(
            warehouse: const Warehouse(
              id: 'wh-fail',
              name: 'مخزن عطل مؤقت',
              distanceKm: 3,
              coversArea: 'الجيزة',
              creditStatus: CreditStatus.notActivated,
            ),
            failuresBeforeSuccess: 1,
          ),
        );
        registerWarehouseModule();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(
            CreditRequestPage(warehouseId: 'wh-fail', onBackToPayment: () {}),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('إرسال طلب التفعيل'));
        await tester.pumpAndSettle();
        expectClean(tester, label);
        await expectVisible(tester, find.text('فشل ارسال الطلب'), label, size);
        await expectVisible(tester, find.text('اعادة المحاولة'), label, size);
        expectClean(tester, label);
      }
    }
  });

  // Bottom navigation labels never exceed their lines, Arabic matrix.
  testWidgets('matrix bottom navigation labels arabic', (tester) async {
    const labels = <String>['الرئيسية', 'السلة', 'طلب روشتة', 'حسابي'];
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 'bottomnav $name scale $scale';
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(
            AppBottomNavigationBar(
              selectedDestination: AppBottomNavDestination.prescriptionRequest,
              onDestinationSelected: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expectClean(tester, label);
        for (final text in labels) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(text),
          );
          expect(
            paragraph.didExceedMaxLines,
            isFalse,
            reason: '$label label "$text" truncated',
          );
        }
      }
    }
  });

  // English spot check on the bottom navigation at phone widths.
  testWidgets('matrix bottom navigation labels english spot check', (
    tester,
  ) async {
    const labels = <String>['Home', 'Cart', 'Prescription request', 'Account'];
    for (final size in <Size>[
      const Size(320, 640),
      const Size(375, 812),
      const Size(812, 375),
      const Size(768, 1024),
    ]) {
      final label = 'bottomnav en $size';
      setCombo(tester, size, 1.0);
      await tester.pumpWidget(
        harness(
          AppBottomNavigationBar(
            selectedDestination: AppBottomNavDestination.prescriptionRequest,
            onDestinationSelected: (_) {},
          ),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      expectClean(tester, label);
      for (final text in labels) {
        final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
        expect(
          paragraph.didExceedMaxLines,
          isFalse,
          reason: '$label label "$text" truncated',
        );
      }
    }
  });
}
