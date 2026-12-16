import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/credit_request_page.dart';
import 'package:pharmacist_app/features/warehouse/warehouse_module.dart';

import '../../../support/test_harness.dart';

/// Test double that records every credit request it receives and can fail
/// the first sends before succeeding, so the error and retry paths can be
/// exercised without touching the seeded mock.
final class _FakeWarehouseRepository implements WarehouseRepository {
  _FakeWarehouseRepository({
    required this.warehouse,
    this.failuresBeforeSuccess = 0,
  });

  final Warehouse warehouse;
  int failuresBeforeSuccess;
  final List<CreditActivationRequest> sent = <CreditActivationRequest>[];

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
    sent.add(request);
    if (failuresBeforeSuccess > 0) {
      failuresBeforeSuccess -= 1;
      return const FailureResult(
        Failure.unexpected(debugMessage: 'fake failure'),
      );
    }
    return Success(request);
  }
}

/// Never answers the details fetch until the test completes [gate].
final class _PendingWarehouseRepository implements WarehouseRepository {
  final Completer<Result<WarehouseDetails>> gate =
      Completer<Result<WarehouseDetails>>();

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(String warehouseId) =>
      gate.future;

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) => throw UnimplementedError();

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) => throw UnimplementedError();
}

/// Fails the first load, then stays pending: retry must show loading again.
final class _FailThenPendingWarehouseRepository implements WarehouseRepository {
  final Completer<Result<WarehouseDetails>> gate =
      Completer<Result<WarehouseDetails>>();
  int calls = 0;

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    calls++;
    if (calls == 1) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'mock failure'),
      );
    }
    return gate.future;
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) => throw UnimplementedError();

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var backToPaymentTapCount = 0;

  Future<void> pumpCreditPage(
    WidgetTester tester, {
    String warehouseId = MockWarehouseRepository.primaryWarehouseId,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        CreditRequestPage(
          warehouseId: warehouseId,
          onBackToPayment: () => backToPaymentTapCount += 1,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void useFakeRepository(_FakeWarehouseRepository fake) {
    serviceLocator.registerSingleton<WarehouseRepository>(fake);
    registerWarehouseModule();
  }

  setUp(() async {
    backToPaymentTapCount = 0;
    await resetDependencies();
    registerWarehouseModule();
  });

  tearDown(() async {
    await resetDependencies();
  });

  testWidgets('summary badge shares the warehouse name row at 375', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      testHarness(
        CreditRequestPage(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          onBackToPayment: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final nameRect = tester.getRect(find.text('مخزن النور الطبي'));
    final badgeRect = tester.getRect(find.text('الآجل غير مفعّل'));
    expect(
      badgeRect.top < nameRect.bottom && nameRect.top < badgeRect.bottom,
      isTrue,
    );
  });

  testWidgets('shows the warehouse summary, notes field and info box', (
    tester,
  ) async {
    await pumpCreditPage(tester);

    expect(find.text('طلب تفعيل الآجل'), findsOneWidget);
    expect(find.text('مخزن النور الطبي'), findsOneWidget);
    expect(find.text('6.2 كم • يغطي القاهرة والجيزة'), findsOneWidget);
    expect(find.text('الآجل غير مفعّل'), findsOneWidget);

    expect(find.text('ملاحظات (اختياري)'), findsOneWidget);
    expect(find.text('اكتب أي معلومة تساعد في مراجعة الطلب'), findsOneWidget);
    expect(
      find.text(
        'هيتبعت طلبك مع بيانات صيدليتك للمخزن. المخزن هو اللي يحدد مدة '
        'الآجل وشروطه، وبتتفقوا عليها خارج المنصة. تقدر تكمل الطلب '
        'الحالي نقدًا لحد ما يرد.',
      ),
      findsOneWidget,
    );

    expect(find.text('إرسال طلب التفعيل'), findsOneWidget);
    expect(find.text('رجوع للدفع'), findsOneWidget);
  });

  testWidgets('keeps the chevron back glyph from its own header', (
    tester,
  ) async {
    await pumpCreditPage(tester);

    expect(findAppIcon(AppIcons.back), findsOneWidget);
    expect(findAppIcon(AppIcons.backArrow), findsNothing);
  });

  testWidgets('sending shows the success view and reports back to payment', (
    tester,
  ) async {
    await pumpCreditPage(tester);

    await tester.enterText(find.byType(TextField).first, 'أحتاج آجل 30 يوم');
    await tester.tap(find.text('إرسال طلب التفعيل'));
    await tester.pumpAndSettle();

    expect(find.text('تم إرسال طلب الشراء الآجل'), findsOneWidget);
    expect(
      find.text(
        'هنبلغك أول ما المخزن يرد على طلبك، لحد وقتها تقدر تكمل الطلب نقدًا.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('العودة للدفع'));
    await tester.pumpAndSettle();

    expect(backToPaymentTapCount, 1);
  });

  testWidgets('an active credit warehouse is blocked with an explanation', (
    tester,
  ) async {
    await pumpCreditPage(
      tester,
      warehouseId: MockWarehouseRepository.activeWarehouseId,
    );

    expect(find.text('الآجل مفعّل'), findsOneWidget);
    expect(
      find.text(
        'الآجل مفعّل لصيدليتك مع هذا المخزن بالفعل، فلا تحتاج لإرسال '
        'طلب جديد.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('إرسال طلب التفعيل'));
    await tester.pumpAndSettle();

    expect(find.text('تم إرسال طلب الشراء الآجل'), findsNothing);
    final mock =
        serviceLocator<WarehouseRepository>() as MockWarehouseRepository;
    expect(mock.creditRequestCallCount, 0);
  });

  testWidgets('a warehouse awaiting a credit reply cannot send again', (
    tester,
  ) async {
    final fake = _FakeWarehouseRepository(
      warehouse: const Warehouse(
        id: 'wh-requested',
        name: 'مخزن طلب سابق',
        distanceKm: 2,
        coversArea: 'القاهرة',
        creditStatus: CreditStatus.requested,
      ),
    );
    await resetDependencies();
    useFakeRepository(fake);

    await pumpCreditPage(tester, warehouseId: 'wh-requested');

    expect(find.text('الآجل قيد المراجعة'), findsOneWidget);
    expect(
      find.text('تم إرسال طلب تفعيل الآجل بالفعل، وفي انتظار رد المخزن.'),
      findsOneWidget,
    );

    await tester.tap(find.text('إرسال طلب التفعيل'));
    await tester.pumpAndSettle();

    expect(fake.sent, isEmpty);
  });

  testWidgets('retry after a failure keeps the entered notes', (tester) async {
    final fake = _FakeWarehouseRepository(
      warehouse: const Warehouse(
        id: 'wh-fail',
        name: 'مخزن عطل مؤقت',
        distanceKm: 3,
        coversArea: 'الجيزة',
        creditStatus: CreditStatus.notActivated,
      ),
      failuresBeforeSuccess: 1,
    );
    await resetDependencies();
    useFakeRepository(fake);

    await pumpCreditPage(tester, warehouseId: 'wh-fail');

    await tester.enterText(find.byType(TextField).first, 'أحتاج آجل 30 يوم');
    await tester.tap(find.text('إرسال طلب التفعيل'));
    await tester.pumpAndSettle();

    expect(find.text('فشل ارسال الطلب'), findsOneWidget);
    expect(
      find.text('حصلت مشكلة أثناء إرسال طلبك للمخزن. جرّب تاني.'),
      findsOneWidget,
    );

    await tester.tap(find.text('اعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(find.text('تم إرسال طلب الشراء الآجل'), findsOneWidget);
    expect(fake.sent.map((request) => request.note), <String?>[
      'أحتاج آجل 30 يوم',
      'أحتاج آجل 30 يوم',
    ]);
  });

  testWidgets('success view shows its illustration fading and rising', (
    tester,
  ) async {
    await pumpCreditPage(tester);

    await tester.enterText(find.byType(TextField).first, 'أحتاج آجل 30 يوم');
    await tester.tap(find.text('إرسال طلب التفعيل'));
    await tester.pump();

    final illustration = find.byKey(
      const ValueKey('creditIllustrationSuccess'),
    );
    expect(illustration, findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(of: illustration, matching: find.byType(Image)),
    );
    expect(
      (image.image as AssetImage).assetName,
      'assets/illustrations/credit_request_success.png',
    );
    expect(image.semanticLabel, isNotNull);

    final opacityFinder = find.descendant(
      of: illustration,
      matching: find.byType(Opacity),
    );
    expect(tester.widget<Opacity>(opacityFinder).opacity, lessThan(1));

    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(opacityFinder).opacity, 1);
  });

  testWidgets('error view shows the failure illustration', (tester) async {
    final fake = _FakeWarehouseRepository(
      warehouse: const Warehouse(
        id: 'wh-fail',
        name: 'مخزن عطل مؤقت',
        distanceKm: 3,
        coversArea: 'الجيزة',
        creditStatus: CreditStatus.notActivated,
      ),
      failuresBeforeSuccess: 1,
    );
    await resetDependencies();
    useFakeRepository(fake);

    await pumpCreditPage(tester, warehouseId: 'wh-fail');

    await tester.enterText(find.byType(TextField).first, 'أحتاج آجل 30 يوم');
    await tester.tap(find.text('إرسال طلب التفعيل'));
    await tester.pumpAndSettle();

    final illustration = find.byKey(
      const ValueKey('creditIllustrationFailure'),
    );
    expect(illustration, findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(of: illustration, matching: find.byType(Image)),
    );
    expect(
      (image.image as AssetImage).assetName,
      'assets/illustrations/credit_request_failure.png',
    );
    expect(image.semanticLabel, isNotNull);
  });

  testWidgets('reduced motion shows the illustration without animating', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: CreditRequestPage(
              warehouseId: MockWarehouseRepository.primaryWarehouseId,
              onBackToPayment: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'أحتاج آجل 30 يوم');
    await tester.tap(find.text('إرسال طلب التفعيل'));
    await tester.pump();

    final illustration = find.byKey(
      const ValueKey('creditIllustrationSuccess'),
    );
    final opacityFinder = find.descendant(
      of: illustration,
      matching: find.byType(Opacity),
    );
    expect(tester.widget<Opacity>(opacityFinder).opacity, 1);
  });

  testWidgets('cancel after a failure returns to the form with the note', (
    tester,
  ) async {
    final fake = _FakeWarehouseRepository(
      warehouse: const Warehouse(
        id: 'wh-fail',
        name: 'مخزن عطل مؤقت',
        distanceKm: 3,
        coversArea: 'الجيزة',
        creditStatus: CreditStatus.notActivated,
      ),
      failuresBeforeSuccess: 1,
    );
    await resetDependencies();
    useFakeRepository(fake);

    await pumpCreditPage(tester, warehouseId: 'wh-fail');

    await tester.enterText(find.byType(TextField).first, 'أحتاج آجل 30 يوم');
    await tester.tap(find.text('إرسال طلب التفعيل'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(find.text('إرسال طلب التفعيل'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField).first);
    expect(field.controller?.text, 'أحتاج آجل 30 يوم');
  });

  Future<void> usePendingRepository(WarehouseRepository repository) async {
    await resetDependencies();
    serviceLocator.registerSingleton<WarehouseRepository>(repository);
    registerWarehouseModule();
  }

  Future<void> pumpCreditAt(WidgetTester tester, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      testHarness(
        CreditRequestPage(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          onBackToPayment: () {},
        ),
        freshApp: true,
      ),
    );
  }

  testWidgets('loading shows the skeleton form, loaded shows none', (
    tester,
  ) async {
    final repository = _PendingWarehouseRepository();
    await usePendingRepository(repository);

    await pumpCreditAt(tester, 390);
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(find.byType(AppCard), findsWidgets);

    repository.gate.complete(
      await MockWarehouseRepository().fetchWarehouseDetails(
        MockWarehouseRepository.primaryWarehouseId,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text('مخزن النور الطبي'), findsOneWidget);
  });

  testWidgets('error shows no skeleton and retry returns to it', (
    tester,
  ) async {
    final repository = _FailThenPendingWarehouseRepository();
    await usePendingRepository(repository);

    await pumpCreditAt(tester, 390);
    await tester.pumpAndSettle();

    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
    // The bottom bar stays visible on a load error even though the send
    // action is disabled until a warehouse is loaded.
    expect(find.text('إرسال طلب التفعيل'), findsOneWidget);
    expect(find.text('رجوع للدفع'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);

    repository.gate.complete(
      await MockWarehouseRepository().fetchWarehouseDetails(
        MockWarehouseRepository.primaryWarehouseId,
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('english locale renders the credit form strings', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      testHarness(
        CreditRequestPage(
          warehouseId: MockWarehouseRepository.primaryWarehouseId,
          onBackToPayment: () {},
        ),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Request credit activation'), findsWidgets);
    expect(find.text('Notes (optional)'), findsOneWidget);
    expect(find.text('Send activation request'), findsOneWidget);
    expect(find.text('Back to payment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('negative and NaN distances never render broken', (tester) async {
    Future<void> pumpWithDistance(double distanceKm) async {
      await resetDependencies();
      useFakeRepository(
        _FakeWarehouseRepository(
          warehouse: Warehouse(
            id: MockWarehouseRepository.primaryWarehouseId,
            name: 'مخزن النور الطبي',
            distanceKm: distanceKm,
            coversArea: 'القاهرة والجيزة',
            creditStatus: CreditStatus.notActivated,
          ),
        ),
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 1100);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        testHarness(
          CreditRequestPage(
            warehouseId: MockWarehouseRepository.primaryWarehouseId,
            onBackToPayment: () {},
          ),
          freshApp: true,
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpWithDistance(-2);
    expect(find.text('0 متر • يغطي القاهرة والجيزة'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpWithDistance(double.nan);
    expect(find.text('0 متر • يغطي القاهرة والجيزة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the note field caps input at the recorded limit', (
    tester,
  ) async {
    await pumpCreditPage(tester);

    await tester.enterText(find.byType(TextField).first, 'a' * 600);
    await tester.pump();

    final field = tester.widget<TextField>(find.byType(TextField).first);
    expect(field.maxLength, 500);
    expect(field.controller!.text.length, 500);
  });

  for (final width in <double>[360, 375]) {
    testWidgets('skeleton summary card matches loaded height at $width', (
      tester,
    ) async {
      Future<double> summaryHeight(WarehouseRepository repository) async {
        await usePendingRepository(repository);
        await pumpCreditAt(tester, width);
        await tester.pump();
        return tester.getSize(find.byType(AppCard).first).height;
      }

      final pending = _PendingWarehouseRepository();
      final skeletonHeight = await summaryHeight(pending);
      pending.gate.complete(
        await MockWarehouseRepository().fetchWarehouseDetails(
          MockWarehouseRepository.primaryWarehouseId,
        ),
      );

      final loadedHeight = await summaryHeight(MockWarehouseRepository());

      expect(skeletonHeight, closeTo(loadedHeight, 2));
    });
  }
}
