import 'package:flutter/rendering.dart' show RenderBox, RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/patient_request/data/mock_patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/patient_request_module.dart';
import 'package:pharmacist_app/features/patient_request/presentation/pages/chosen_order_page.dart';
import 'package:pharmacist_app/features/patient_request/presentation/pages/patient_request_details_page.dart';
import 'package:pharmacist_app/features/patient_request/presentation/pages/patient_request_list_page.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/credit_request_page.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/warehouse_details_page.dart';
import 'package:pharmacist_app/features/warehouse/warehouse_module.dart';

import 'support/test_harness.dart';

/// A repository that returns no requests, for the empty state.
final class _EmptyRepository implements PatientRequestRepository {
  @override
  Future<Result<List<PatientRequest>>> fetchRequests({
    RequestStatus? status,
  }) async => const Success(<PatientRequest>[]);

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      throw UnimplementedError();

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      throw UnimplementedError();

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) =>
      throw UnimplementedError();

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) => throw UnimplementedError();

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) =>
      throw UnimplementedError();

  @override
  Future<Result<ChatMessage>> sendChatMessage(String requestId, String body) =>
      throw UnimplementedError();
}

/// A repository whose first offer send fails.
final class _FailFirstSendRepository implements PatientRequestRepository {
  _FailFirstSendRepository(this._delegate);

  final PatientRequestRepository _delegate;
  int _sendAttempts = 0;

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      _delegate.fetchRequests(status: status);

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      _delegate.fetchRequestDetails(requestId);

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) async {
    _sendAttempts += 1;
    if (_sendAttempts == 1) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'send failed once'),
      );
    }
    return _delegate.sendOffer(offer);
  }

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) =>
      _delegate.fetchChosenOrder(requestId);

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) => _delegate.advanceOrderStatus(requestId, nextStatus);

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) =>
      _delegate.fetchChatMessages(requestId);

  @override
  Future<Result<ChatMessage>> sendChatMessage(String requestId, String body) =>
      _delegate.sendChatMessage(requestId, body);
}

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

  const geometries = <(String, Size)>[
    ('320 portrait', Size(320, 640)),
    ('360 portrait', Size(360, 780)),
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

  Future<void> usePatientMock() async {
    await resetDependencies();
    registerPatientRequestModule();
  }

  Future<void> useWarehouseMock() async {
    await resetDependencies();
    registerWarehouseModule();
  }

  Future<void> driveSendOffer(
    WidgetTester tester,
    Size size, {
    String availableLabel = 'متوفر',
    String priceHint = 'السعر بالجنية المصري',
    String sendLabel = 'ارسال العرض',
  }) async {
    final chip = find.text(availableLabel);
    await reveal(tester, chip, size);
    // On the surface is not enough: in landscape the chip can sit under
    // the fixed bottom button. ensureVisible lifts it into the scroll
    // viewport, above that button, before the tap.
    await tester.ensureVisible(chip.first);
    await tester.pumpAndSettle();
    await tester.tap(chip.first);
    await tester.pumpAndSettle();
    final priceField = find.widgetWithText(TextFormField, priceHint);
    await reveal(tester, priceField, size);
    await tester.enterText(priceField, '250');
    await tester.pumpAndSettle();
    final sendButton = find.text(sendLabel);
    await reveal(tester, sendButton, size);
    await tester.tap(sendButton.first);
    await tester.pumpAndSettle();
  }

  setUp(() async {
    await resetDependencies();
  });

  tearDown(() async {
    await resetDependencies();
  });

  // Section 4 screen 01: loaded request list.
  testWidgets('matrix screen 01 request list loaded', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 'screen01 $name scale $scale';
        await usePatientMock();
        setCombo(tester, size, scale);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(
          harness(PatientRequestListPage(onReviewRequest: (_) {})),
        );
        await tester.pumpAndSettle();
        expectClean(tester, label);
        await expectVisible(
          tester,
          find.text('طلب دواء req-001'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('راجع الروشتة').first,
          label,
          size,
          scroll: true,
        );
        expectClean(tester, label);
      }
    }
  });

  // Section 4 screen 02: empty request list.
  testWidgets('matrix screen 02 request list empty', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 'screen02 $name scale $scale';
        await resetDependencies();
        serviceLocator.registerSingleton<PatientRequestRepository>(
          _EmptyRepository(),
        );
        registerPatientRequestModule();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(PatientRequestListPage(onReviewRequest: (_) {})),
        );
        await tester.pumpAndSettle();
        expectClean(tester, label);
        await expectVisible(
          tester,
          find.text('لم يتم ارسال طلبات بعد!'),
          label,
          size,
        );
        expectClean(tester, label);
      }
    }
  });

  // Section 4 screen 03: reply form.
  testWidgets('matrix screen 03 reply form', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 'screen03 $name scale $scale';
        await usePatientMock();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(
            PatientRequestDetailsPage(
              requestId: 'req-001',
              onOpenChosenOrder: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expectClean(tester, label);
        await expectVisible(
          tester,
          find.text('الروشتة المرفقة'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('غير متوفر'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(tester, find.text('ارسال العرض'), label, size);
        expectClean(tester, label);
      }
    }
  });

  // Section 4 screen 04: reply sent.
  testWidgets('matrix screen 04 reply sent', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 'screen04 $name scale $scale';
        await usePatientMock();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(
            PatientRequestDetailsPage(
              requestId: 'req-001',
              onOpenChosenOrder: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        await driveSendOffer(tester, size);
        expectClean(tester, label);
        await expectVisible(
          tester,
          find.text('تم إرسال ردك'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('عرض الطلب'),
          label,
          size,
          scroll: true,
        );
        expectClean(tester, label);
      }
    }
  });

  // Section 4 screen 05: send failed.
  testWidgets('matrix screen 05 reply failed', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 'screen05 $name scale $scale';
        await resetDependencies();
        serviceLocator.registerSingleton<PatientRequestRepository>(
          _FailFirstSendRepository(MockPatientRequestRepository()),
        );
        registerPatientRequestModule();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(
            PatientRequestDetailsPage(
              requestId: 'req-001',
              onOpenChosenOrder: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        await driveSendOffer(tester, size);
        expectClean(tester, label);
        await expectVisible(
          tester,
          find.text('فشل ارسال الرد'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('اعادة المحاولة'),
          label,
          size,
          scroll: true,
        );
        expectClean(tester, label);
      }
    }
  });

  // Section 4 screen 06: chosen order with timeline.
  testWidgets('matrix screen 06 chosen order', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 'screen06 $name scale $scale';
        await usePatientMock();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(const ChosenOrderPage(requestId: 'req-001')),
        );
        await tester.pumpAndSettle();
        expectClean(tester, label);
        await expectVisible(
          tester,
          find.text('حالة الطلب'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('ملخص الطلب'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('بيانات المريض'),
          label,
          size,
          scroll: true,
        );
        expectClean(tester, label);
      }
    }
  });

  // Section 4 screen 07: patient chat sheet.
  testWidgets('matrix screen 07 chat sheet', (tester) async {
    for (final (name, size) in geometries) {
      for (final scale in scales) {
        final label = 'screen07 $name scale $scale';
        await usePatientMock();
        setCombo(tester, size, scale);
        await tester.pumpWidget(
          harness(const ChosenOrderPage(requestId: 'req-001')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('chosenOpenChat')));
        await tester.pumpAndSettle();
        expectClean(tester, label);
        final field = find.widgetWithText(TextField, 'اكتب رسالتك...');
        expect(field, findsOneWidget, reason: label);
        final rect = tester.getRect(field);
        expect(
          rect.top >= -1 && rect.bottom <= size.height + 1,
          isTrue,
          reason: '$label chat input off surface: $rect at $size',
        );
        await expectVisible(
          tester,
          find.byKey(const Key('chatSendButton')),
          label,
          size,
        );
        expectClean(tester, label);
      }
    }
  });

  // Chat input stays above a simulated keyboard inset.
  testWidgets('chat input stays above keyboard inset', (tester) async {
    await usePatientMock();
    const size = Size(375, 812);
    setCombo(tester, size, 1.0);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      harness(const ChosenOrderPage(requestId: 'req-001')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chosenOpenChat')));
    await tester.pumpAndSettle();
    expectClean(tester, 'chat keyboard inset');
    final field = find.widgetWithText(TextField, 'اكتب رسالتك...');
    final rect = tester.getRect(field);
    expect(
      rect.bottom,
      lessThanOrEqualTo(size.height - 300 + 1),
      reason: 'chat input rect $rect covers keyboard inset',
    );
  });

  // The form primary button stays reachable above the keyboard inset:
  // the device showed it slid under the IME.
  testWidgets('primary button stays above keyboard inset', (tester) async {
    await usePatientMock();
    const size = Size(375, 812);
    setCombo(tester, size, 1.0);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      harness(
        PatientRequestDetailsPage(
          requestId: 'req-001',
          onOpenChosenOrder: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expectClean(tester, 'details keyboard inset');
    final rect = tester.getRect(find.text('ارسال العرض'));
    expect(
      rect.bottom,
      lessThanOrEqualTo(size.height - 300 + 1),
      reason: 'send button rect $rect covers keyboard inset',
    );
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
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('العودة للدفع'),
          label,
          size,
          scroll: true,
        );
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
        await expectVisible(
          tester,
          find.text('فشل ارسال الطلب'),
          label,
          size,
          scroll: true,
        );
        await expectVisible(
          tester,
          find.text('اعادة المحاولة'),
          label,
          size,
          scroll: true,
        );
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

  // English spot check on the request list at a narrow phone width.
  testWidgets('matrix english spot check request list', (tester) async {
    await usePatientMock();
    setCombo(tester, const Size(320, 640), 1.0);
    await tester.pumpWidget(
      harness(
        PatientRequestListPage(onReviewRequest: (_) {}),
        locale: AppLocalizationConfig.english,
      ),
    );
    await tester.pumpAndSettle();
    expectClean(tester, 'english list');
    expect(find.text('Prescription requests'), findsWidgets);
  });

  // Tablet and wide content stays inside the existing width cap.
  testWidgets('tablet and wide content stays capped', (tester) async {
    for (final size in <Size>[
      const Size(768, 1024),
      const Size(1024, 768),
      const Size(1024, 1366),
    ]) {
      await usePatientMock();
      setCombo(tester, size, 1.0);
      await tester.pumpWidget(
        harness(PatientRequestListPage(onReviewRequest: (_) {})),
      );
      await tester.pumpAndSettle();
      expectClean(tester, 'cap $size');
      final card = tester.getRect(find.text('طلب دواء req-001'));
      expect(
        card.width,
        lessThanOrEqualTo(640),
        reason: 'card width ${card.width} exceeds cap at $size',
      );
    }
  });

  // English walk over every section 4 and 7 screen at 1.3 text scale,
  // from 320 up to tablet width.
  testWidgets('matrix english walk at 320, 360, 375 and tablet, scale 1.3', (
    tester,
  ) async {
    const scale = 1.3;
    const sizes = <(String, Size)>[
      ('320', Size(320, 640)),
      ('360', Size(360, 780)),
      ('375', Size(375, 812)),
      ('tablet', Size(768, 1024)),
    ];
    final l10n = await loadLocalizations(AppLocalizationConfig.english);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final (sizeName, size) in sizes) {
      setCombo(tester, size, scale);

      // 01 loaded request list.
      var label = 'en 01 $sizeName';
      await usePatientMock();
      await tester.pumpWidget(
        harness(
          PatientRequestListPage(onReviewRequest: (_) {}),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      expectClean(tester, label);
      expect(find.text(l10n.requestsTitle), findsWidgets);
      await expectVisible(
        tester,
        find.text(l10n.requestReviewPrescription),
        label,
        size,
        scroll: true,
      );
      expectClean(tester, label);

      // 02 empty request list.
      label = 'en 02 $sizeName';
      await resetDependencies();
      serviceLocator.registerSingleton<PatientRequestRepository>(
        _EmptyRepository(),
      );
      registerPatientRequestModule();
      await tester.pumpWidget(
        harness(
          PatientRequestListPage(onReviewRequest: (_) {}),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.requestsEmptyTitle),
        label,
        size,
      );
      await expectVisible(
        tester,
        find.text(l10n.requestsEmptyMessage),
        label,
        size,
      );
      expectClean(tester, label);

      // 03 reply form.
      label = 'en 03 $sizeName';
      await usePatientMock();
      await tester.pumpWidget(
        harness(
          PatientRequestDetailsPage(
            requestId: 'req-001',
            onOpenChosenOrder: (_) {},
          ),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.attachedPrescriptionTitle),
        label,
        size,
        scroll: true,
      );
      await expectVisible(tester, find.text(l10n.sendOfferAction), label, size);
      expectClean(tester, label);

      // 04 offer sent.
      label = 'en 04 $sizeName';
      await usePatientMock();
      await tester.pumpWidget(
        harness(
          PatientRequestDetailsPage(
            requestId: 'req-001',
            onOpenChosenOrder: (_) {},
          ),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      await driveSendOffer(
        tester,
        size,
        availableLabel: l10n.availabilityFull,
        priceHint: l10n.prescriptionPriceHint,
        sendLabel: l10n.sendOfferAction,
      );
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.sendSuccessTitle),
        label,
        size,
        scroll: true,
      );
      await expectVisible(
        tester,
        find.text(l10n.viewRequestAction),
        label,
        size,
        scroll: true,
      );
      expectClean(tester, label);

      // 05 offer send failed.
      label = 'en 05 $sizeName';
      await resetDependencies();
      serviceLocator.registerSingleton<PatientRequestRepository>(
        _FailFirstSendRepository(MockPatientRequestRepository()),
      );
      registerPatientRequestModule();
      await tester.pumpWidget(
        harness(
          PatientRequestDetailsPage(
            requestId: 'req-001',
            onOpenChosenOrder: (_) {},
          ),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      await driveSendOffer(
        tester,
        size,
        availableLabel: l10n.availabilityFull,
        priceHint: l10n.prescriptionPriceHint,
        sendLabel: l10n.sendOfferAction,
      );
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.sendFailureTitle),
        label,
        size,
        scroll: true,
      );
      await expectVisible(
        tester,
        find.text(l10n.actionRetry),
        label,
        size,
        scroll: true,
      );
      expectClean(tester, label);

      // 06 chosen order.
      label = 'en 06 $sizeName';
      await usePatientMock();
      await tester.pumpWidget(
        harness(
          const ChosenOrderPage(requestId: 'req-001'),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.orderStatusTitle),
        label,
        size,
        scroll: true,
      );
      await expectVisible(
        tester,
        find.text(l10n.orderSummaryTitle),
        label,
        size,
        scroll: true,
      );
      await expectVisible(
        tester,
        find.text(l10n.patientInfoTitle),
        label,
        size,
        scroll: true,
      );
      expectClean(tester, label);

      // 07 chat sheet.
      label = 'en 07 $sizeName';
      await usePatientMock();
      await tester.pumpWidget(
        harness(
          const ChosenOrderPage(requestId: 'req-001'),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chosenOpenChat')));
      await tester.pumpAndSettle();
      expectClean(tester, label);
      final chatField = find.widgetWithText(TextField, l10n.chatInputHint);
      expect(chatField, findsOneWidget, reason: label);
      final chatRect = tester.getRect(chatField);
      expect(
        chatRect.top >= -1 && chatRect.bottom <= size.height + 1,
        isTrue,
        reason: '$label chat input off surface: $chatRect',
      );
      await expectVisible(
        tester,
        find.byKey(const Key('chatSendButton')),
        label,
        size,
      );
      expectClean(tester, label);

      // Section 7 screen 01: warehouse details.
      label = 'en s7-01 $sizeName';
      await useWarehouseMock();
      await tester.pumpWidget(
        harness(
          WarehouseDetailsPage(
            warehouseId: MockWarehouseRepository.primaryWarehouseId,
            onRequestCredit: () async {},
          ),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.creditRequestActivationAction),
        label,
        size,
        scroll: true,
      );
      await expectVisible(
        tester,
        find.text(l10n.addToCartAction),
        label,
        size,
        scroll: true,
      );
      expectClean(tester, label);

      // Section 7 screen 02: credit request form.
      label = 'en s7-02 $sizeName';
      await useWarehouseMock();
      await tester.pumpWidget(
        harness(
          CreditRequestPage(
            warehouseId: MockWarehouseRepository.primaryWarehouseId,
            onBackToPayment: () {},
          ),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.creditNotesLabel),
        label,
        size,
        scroll: true,
      );
      await expectVisible(
        tester,
        find.text(l10n.sendCreditRequestAction),
        label,
        size,
      );
      expectClean(tester, label);

      // Section 7 screen 03: credit request sent.
      label = 'en s7-03 $sizeName';
      await useWarehouseMock();
      await tester.pumpWidget(
        harness(
          CreditRequestPage(
            warehouseId: MockWarehouseRepository.primaryWarehouseId,
            onBackToPayment: () {},
          ),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.sendCreditRequestAction));
      await tester.pumpAndSettle();
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.creditRequestSuccessTitle),
        label,
        size,
        scroll: true,
      );
      await expectVisible(
        tester,
        find.text(l10n.creditBackToPaymentAction),
        label,
        size,
        scroll: true,
      );
      expectClean(tester, label);

      // Section 7 screen 04: credit send failed.
      label = 'en s7-04 $sizeName';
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
      await tester.pumpWidget(
        harness(
          CreditRequestPage(warehouseId: 'wh-fail', onBackToPayment: () {}),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.sendCreditRequestAction));
      await tester.pumpAndSettle();
      expectClean(tester, label);
      await expectVisible(
        tester,
        find.text(l10n.creditRequestErrorTitle),
        label,
        size,
        scroll: true,
      );
      await expectVisible(
        tester,
        find.text(l10n.actionRetry),
        label,
        size,
        scroll: true,
      );
      expectClean(tester, label);

      // Bottom navigation at 1.3 scale.
      label = 'en bottomnav $sizeName';
      setCombo(tester, size, scale);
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
      for (final text in <String>[
        l10n.navHome,
        l10n.navCart,
        l10n.navPrescriptionRequest,
        l10n.navAccount,
      ]) {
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
