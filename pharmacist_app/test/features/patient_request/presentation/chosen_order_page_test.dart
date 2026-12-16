import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/patient_request/data/mock_patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/patient_request_module.dart';
import 'package:pharmacist_app/features/patient_request/presentation/pages/chosen_order_page.dart';

import '../../../support/test_harness.dart';

/// Never answers the order fetch until the test completes [gate].
final class _PendingRepository implements PatientRequestRepository {
  final Completer<Result<ChosenOrder>> gate = Completer<Result<ChosenOrder>>();

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      throw UnimplementedError();

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      throw UnimplementedError();

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      throw UnimplementedError();

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) => gate.future;

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) => throw UnimplementedError();

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) async =>
      const Success(<ChatMessage>[]);

  @override
  Future<Result<ChatMessage>> sendChatMessage(String requestId, String body) =>
      throw UnimplementedError();
}

/// Fails the first load, then stays pending: retry must show loading again.
final class _FailThenPendingRepository implements PatientRequestRepository {
  final Completer<Result<ChosenOrder>> gate = Completer<Result<ChosenOrder>>();
  int calls = 0;

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      throw UnimplementedError();

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      throw UnimplementedError();

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      throw UnimplementedError();

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) async {
    calls++;
    if (calls == 1) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'mock failure'),
      );
    }
    return gate.future;
  }

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) => throw UnimplementedError();

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) async =>
      const Success(<ChatMessage>[]);

  @override
  Future<Result<ChatMessage>> sendChatMessage(String requestId, String body) =>
      throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpChosenPage(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(const ChosenOrderPage(requestId: 'req-001')),
    );
    await tester.pumpAndSettle();
  }

  setUp(() async {
    await resetDependencies();
    registerPatientRequestModule();
  });

  tearDown(() async {
    await resetDependencies();
  });

  testWidgets('shows timeline, summary and revealed patient details', (
    tester,
  ) async {
    await pumpChosenPage(tester);

    expect(find.text('تفاصيل الطلب'), findsOneWidget);
    expect(find.text('حالة الطلب'), findsOneWidget);
    expect(find.text('تم الاختيار'), findsOneWidget);
    expect(find.text('قيد التجهيز'), findsWidgets);
    expect(find.text('جاهز للاستلام'), findsOneWidget);
    expect(find.text('تم التسليم'), findsOneWidget);

    expect(findAppIcon(AppIcons.sealCheck), findsOneWidget);
    expect(findAppIcon(AppIcons.clock), findsNWidgets(3));

    expect(find.text('ملخص الطلب'), findsOneWidget);
    expect(find.text('الروشتة المرفقة'), findsOneWidget);
    expect(find.text('صورة واحدة'), findsOneWidget);
    expect(find.text('عرض الروشتة'), findsOneWidget);

    expect(find.text('بيانات المريض'), findsOneWidget);
    expect(find.text('أحمد محمود'), findsOneWidget);
    expect(find.text('01001234567'), findsOneWidget);
    expect(find.text('شارع الطيران، مدينة نصر، القاهرة'), findsOneWidget);
    expect(find.text('فتح علي الخريطة'), findsOneWidget);
  });

  testWidgets('advance button moves the order one step only', (tester) async {
    await pumpChosenPage(tester);

    await tester.ensureVisible(find.text('قيد التجهيز').last);
    await tester.tap(find.text('قيد التجهيز').last);
    await tester.pumpAndSettle();

    expect(find.text('جاهز للاستلام'), findsWidgets);
    // The preparing step is now current, so the action advances to ready.
    expect(find.text('تم التسليم'), findsOneWidget);
  });

  testWidgets('chat sheet shows the thread and sends a message', (
    tester,
  ) async {
    await pumpChosenPage(tester);

    await tester.tap(find.byKey(const Key('chosenOpenChat')));
    await tester.pumpAndSettle();

    expect(find.text('محادثة أحمد محمود'), findsOneWidget);
    expect(find.text('مساء الخير، هل الدواء متوفر اليوم؟'), findsOneWidget);
    expect(
      find.text('مساء النور، نعم متوفر، جار تجهيزه لحضرتك'),
      findsOneWidget,
    );
    expect(find.text('اكتب رسالتك...'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'اكتب رسالتك...'),
      'الدواء جاهز بعد ساعة',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('chatSendButton')));
    await tester.pumpAndSettle();

    expect(find.text('الدواء جاهز بعد ساعة'), findsOneWidget);
  });

  testWidgets('a blank chat message is rejected', (tester) async {
    await pumpChosenPage(tester);

    await tester.tap(find.byKey(const Key('chosenOpenChat')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'اكتب رسالتك...'),
      '   ',
    );
    await tester.pump();

    final sendButton = tester.widget<AppIconButton>(
      find.byKey(const Key('chatSendButton')),
    );
    expect(sendButton.onPressed, isNull);
    // Nothing was sent: the thread still holds only the seeded messages.
    expect(find.text('مساء الخير، هل الدواء متوفر اليوم؟'), findsOneWidget);
  });

  testWidgets('a failed chat send keeps the text and says so', (tester) async {
    await resetDependencies();
    serviceLocator.registerSingleton<PatientRequestRepository>(
      _FailingChatRepository(),
    );
    registerPatientRequestModule();

    await pumpChosenPage(tester);

    await tester.tap(find.byKey(const Key('chosenOpenChat')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'اكتب رسالتك...'),
      'رسالة تجريبية',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('chatSendButton')));
    await tester.pumpAndSettle();

    // The failure is said out loud, and the typed text survives for a retry.
    expect(find.text('تعذر إرسال الرسالة'), findsWidgets);
    final field = tester.widget<TextField>(
      find.widgetWithText(TextField, 'رسالة تجريبية'),
    );
    expect(field.controller?.text, 'رسالة تجريبية');

    // Let the snack bar's own timer expire before the test ends.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a long chat thread opens at the latest message', (tester) async {
    await resetDependencies();
    serviceLocator.registerSingleton<PatientRequestRepository>(
      _LongChatRepository(),
    );
    registerPatientRequestModule();

    await pumpChosenPage(tester);

    await tester.tap(find.byKey(const Key('chosenOpenChat')));
    await tester.pumpAndSettle();

    // The tail of the thread is on screen; the middle was never built.
    expect(find.text('رسالة رقم 20'), findsNothing);
    expect(find.text('رسالة رقم 40'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'اكتب رسالتك...'),
      'رسالة أخيرة',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('chatSendButton')));
    await tester.pumpAndSettle();

    expect(find.text('رسالة أخيرة'), findsOneWidget);
  });

  testWidgets('view prescription link keeps a full 48dp tap target', (
    tester,
  ) async {
    await pumpChosenPage(tester);

    final link = find
        .ancestor(of: find.text('عرض الروشتة'), matching: find.byType(InkWell))
        .first;
    final size = tester.getSize(link);
    expect(size.height, greaterThanOrEqualTo(48), reason: 'link: $size');
  });

  testWidgets('patient contact stays hidden until the pharmacy is chosen', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator.registerSingleton<PatientRequestRepository>(
      _UnchosenRepository(),
    );
    registerPatientRequestModule();

    await pumpChosenPage(tester);

    // The contact fields exist on the order but never enter the tree.
    expect(find.text('Hidden Name XYZ'), findsNothing);
    expect(find.text('01099999999'), findsNothing);
    expect(find.text('Hidden Address XYZ'), findsNothing);
    expect(
      find.text('بيانات المريض تظهر بعد اختيار المريض لصيدليتك.'),
      findsOneWidget,
    );

    await resetDependencies();
    registerPatientRequestModule();
    await tester.pumpWidget(
      testHarness(const ChosenOrderPage(requestId: 'req-001'), freshApp: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('أحمد محمود'), findsOneWidget);
    expect(find.text('01001234567'), findsOneWidget);
    expect(find.text('شارع الطيران، مدينة نصر، القاهرة'), findsOneWidget);
    expect(
      find.text('بيانات المريض تظهر بعد اختيار المريض لصيدليتك.'),
      findsNothing,
    );
  });

  Future<void> registerRepository(PatientRequestRepository repository) async {
    await resetDependencies();
    serviceLocator.registerSingleton<PatientRequestRepository>(repository);
    registerPatientRequestModule();
  }

  Future<void> pumpChosenAt(WidgetTester tester, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      testHarness(const ChosenOrderPage(requestId: 'req-001'), freshApp: true),
    );
  }

  testWidgets('loading shows the skeleton body, loaded shows none', (
    tester,
  ) async {
    final repository = _PendingRepository();
    await registerRepository(repository);

    await pumpChosenAt(tester, 390);
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(find.byType(AppCard), findsWidgets);

    repository.gate.complete(
      await MockPatientRequestRepository().fetchChosenOrder('req-001'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text('حالة الطلب'), findsOneWidget);
  });

  testWidgets('error shows no skeleton and retry returns to it', (
    tester,
  ) async {
    final repository = _FailThenPendingRepository();
    await registerRepository(repository);

    await pumpChosenAt(tester, 390);
    await tester.pumpAndSettle();

    final l10n = await loadLocalizations(const Locale('ar'));
    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text(l10n.actionRetry), findsOneWidget);

    await tester.tap(find.text(l10n.actionRetry));
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);

    repository.gate.complete(
      await MockPatientRequestRepository().fetchChosenOrder('req-001'),
    );
    await tester.pumpAndSettle();
  });

  for (final width in <double>[360, 375]) {
    testWidgets('skeleton timeline card matches loaded height at $width', (
      tester,
    ) async {
      Future<double> cardHeight(PatientRequestRepository repository) async {
        await registerRepository(repository);
        await pumpChosenAt(tester, width);
        await tester.pump();
        return tester.getSize(find.byType(AppCard).first).height;
      }

      final pending = _PendingRepository();
      final skeletonHeight = await cardHeight(pending);
      pending.gate.complete(
        await MockPatientRequestRepository().fetchChosenOrder('req-001'),
      );

      final loadedHeight = await cardHeight(MockPatientRequestRepository());

      expect(skeletonHeight, closeTo(loadedHeight, 2));
    });
  }
}

/// An order whose timeline has no chosen entry yet, so the contact rule
/// keeps the patient details hidden.
final class _UnchosenRepository implements PatientRequestRepository {
  ChosenOrder get _order => ChosenOrder(
    request: PatientRequest(
      id: 'req-001',
      createdAt: DateTime.utc(2026, 12, 14, 9),
      responseDeadline: DateTime.utc(2026, 12, 14, 11),
      area: 'مدينة نصر',
      distanceKm: 1.8,
      status: RequestStatus.chosen,
    ),
    patientName: 'Hidden Name XYZ',
    patientPhone: '01099999999',
    patientAddress: 'Hidden Address XYZ',
    latitude: 30.0611,
    longitude: 31.3265,
    timeline: const <OrderTimelineEntry>[],
  );

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) async =>
      Success(_order);

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) async =>
      const Success(<ChatMessage>[]);

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      throw UnimplementedError();

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      throw UnimplementedError();

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      throw UnimplementedError();

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) => throw UnimplementedError();

  @override
  Future<Result<ChatMessage>> sendChatMessage(String requestId, String body) =>
      throw UnimplementedError();
}

/// Every chat send fails with a visible server message, to prove the sheet
/// keeps the typed text and reports the failure instead of dropping both.
final class _FailingChatRepository implements PatientRequestRepository {
  ChosenOrder get _order => ChosenOrder(
    request: PatientRequest(
      id: 'req-001',
      createdAt: DateTime.utc(2026, 12, 14, 9),
      responseDeadline: DateTime.utc(2026, 12, 14, 11),
      area: 'مدينة نصر',
      distanceKm: 1.8,
      status: RequestStatus.chosen,
    ),
    patientName: 'أحمد محمود',
    patientPhone: '01001234567',
    patientAddress: 'شارع الطيران، مدينة نصر، القاهرة',
    latitude: 30.0611,
    longitude: 31.3265,
    timeline: <OrderTimelineEntry>[
      OrderTimelineEntry(
        status: RequestStatus.chosen,
        at: DateTime.utc(2026, 12, 14, 9, 5),
      ),
    ],
  );

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) async =>
      Success(_order);

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) async =>
      const Success(<ChatMessage>[]);

  @override
  Future<Result<ChatMessage>> sendChatMessage(
    String requestId,
    String body,
  ) async => const FailureResult<ChatMessage>(
    Failure.server(serverMessage: 'تعذر إرسال الرسالة'),
  );

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      throw UnimplementedError();

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      throw UnimplementedError();

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      throw UnimplementedError();

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) => throw UnimplementedError();
}

/// A thread longer than the sheet, so only its tail fits on screen.
final class _LongChatRepository implements PatientRequestRepository {
  ChosenOrder get _order => ChosenOrder(
    request: PatientRequest(
      id: 'req-001',
      createdAt: DateTime.utc(2026, 12, 14, 9),
      responseDeadline: DateTime.utc(2026, 12, 14, 11),
      area: 'مدينة نصر',
      distanceKm: 1.8,
      status: RequestStatus.chosen,
    ),
    patientName: 'أحمد محمود',
    patientPhone: '01001234567',
    patientAddress: 'شارع الطيران، مدينة نصر، القاهرة',
    latitude: 30.0611,
    longitude: 31.3265,
    timeline: <OrderTimelineEntry>[
      OrderTimelineEntry(
        status: RequestStatus.chosen,
        at: DateTime.utc(2026, 12, 14, 9, 5),
      ),
    ],
  );

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) async =>
      Success(_order);

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) async =>
      Success(<ChatMessage>[
        for (var i = 1; i <= 40; i++)
          ChatMessage(
            id: 'm$i',
            sender: i.isOdd ? ChatSender.patient : ChatSender.pharmacist,
            body: 'رسالة رقم $i',
            sentAt: DateTime.utc(2026, 12, 14, 9, i),
          ),
      ]);

  @override
  Future<Result<ChatMessage>> sendChatMessage(
    String requestId,
    String body,
  ) async => Success(
    ChatMessage(
      id: 'm41',
      sender: ChatSender.pharmacist,
      body: body,
      sentAt: DateTime.utc(2026, 12, 14, 10),
    ),
  );

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      throw UnimplementedError();

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      throw UnimplementedError();

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      throw UnimplementedError();

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) => throw UnimplementedError();
}
