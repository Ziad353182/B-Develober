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
import 'package:pharmacist_app/features/patient_request/presentation/cubits/send_offer/send_offer_cubit.dart';
import 'package:pharmacist_app/features/patient_request/presentation/pages/patient_request_details_page.dart';

import '../../../support/test_harness.dart';

/// A repository whose first offer send fails, so the send-error view and its
/// retry can be exercised against the real mock otherwise.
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

/// Never answers the details fetch until the test completes [gate].
final class _PendingRepository implements PatientRequestRepository {
  final Completer<Result<PatientRequest>> gate =
      Completer<Result<PatientRequest>>();

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      throw UnimplementedError();

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      gate.future;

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

/// Fails the first load, then stays pending: retry must show loading again.
final class _FailThenPendingRepository implements PatientRequestRepository {
  final Completer<Result<PatientRequest>> gate =
      Completer<Result<PatientRequest>>();
  int calls = 0;

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      throw UnimplementedError();

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) async {
    calls++;
    if (calls == 1) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'mock failure'),
      );
    }
    return gate.future;
  }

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  Future<void> pumpDetailsPage(
    WidgetTester tester, {
    ValueChanged<String>? onOpenChosenOrder,
    VoidCallback? onBack,
    double width = 390,
    double height = 900,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        PatientRequestDetailsPage(
          requestId: 'req-001',
          onOpenChosenOrder: onOpenChosenOrder ?? (_) {},
          onBack: onBack,
        ),
      ),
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

  testWidgets('shows prescription, patient notes and availability options', (
    tester,
  ) async {
    await pumpDetailsPage(tester);

    expect(find.text('تفاصيل الطلب'), findsOneWidget);
    expect(find.text('الروشتة المرفقة'), findsOneWidget);
    expect(find.text('مدينة نصر'), findsOneWidget);
    expect(
      find.text('المريض يحتاج الدواء اليوم قبل الساعة الثانية ظهرا'),
      findsOneWidget,
    );
    expect(find.text('توفر السلع'), findsOneWidget);
    expect(find.text('متوفر'), findsOneWidget);
    expect(find.text('جزئي'), findsOneWidget);
    expect(find.text('غير متوفر'), findsOneWidget);
    expect(find.text('ارسال العرض'), findsOneWidget);
  });

  testWidgets('availability chips keep a full 48dp tap target', (tester) async {
    await pumpDetailsPage(tester);

    final chip = find.ancestor(
      of: find.text('متوفر'),
      matching: find.byType(InkWell),
    );
    final size = tester.getSize(chip);
    expect(size.height, greaterThanOrEqualTo(48), reason: 'chip: $size');
  });

  testWidgets('form metrics match the export at 375', (tester) async {
    await pumpDetailsPage(tester, width: 375, height: 1200);

    final card = find.byType(AppCard).first;
    expect(
      tester.widget<AppCard>(card).padding,
      const EdgeInsets.all(AppSpacing.sm),
    );
    final cardRect = tester.getRect(card);
    expect(tester.getSize(find.byType(AppNetworkImage).first).height, 252);

    final notesBox = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration! as BoxDecoration).color ==
              AppColors.surfaceAccent,
    );
    expect(notesBox, findsOneWidget);
    final notesRect = tester.getRect(notesBox);
    expect(notesRect.top - cardRect.bottom, AppSpacing.xxl);

    final headingFinder = find.text('توفر السلع');
    final headingRect = tester.getRect(headingFinder);
    final heading = tester.widget<Text>(headingFinder);
    expect(heading.style?.fontSize, AppTypography.subtitle.fontSize);
    expect(heading.style?.fontWeight, AppTypography.subtitle.fontWeight);
    expect(headingRect.top - notesRect.bottom, AppSpacing.xxl);

    Finder choice(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(InkWell));
    final full = tester.getRect(choice('متوفر'));
    final partial = tester.getRect(choice('جزئي'));
    final unavailable = tester.getRect(choice('غير متوفر'));
    expect(full.top - headingRect.bottom, AppSpacing.md);
    expect(full.height, AppDimensions.minTapTarget);
    expect(full.left - partial.right, AppSpacing.xs);
    expect(partial.left - unavailable.right, AppSpacing.xs);

    // The painted segmented pill keeps its 38dp floor inside the 48dp target.
    final paintedFull = find.descendant(
      of: choice('متوفر'),
      matching: find.byType(Container),
    );
    expect(tester.getSize(paintedFull.last).height, 38);
  });

  testWidgets('price field appears only for full availability', (tester) async {
    await pumpDetailsPage(tester);

    expect(find.text('السعر بالجنية المصري'), findsNothing);

    await tester.tap(find.text('متوفر'));
    await tester.pumpAndSettle();
    expect(find.textContaining('سعر الروشتة'), findsOneWidget);
    expect(find.text('السعر بالجنية المصري'), findsOneWidget);

    await tester.tap(find.text('جزئي'));
    await tester.pumpAndSettle();
    expect(find.text('السعر بالجنية المصري'), findsNothing);

    await tester.tap(find.text('غير متوفر'));
    await tester.pumpAndSettle();
    expect(find.text('السعر بالجنية المصري'), findsNothing);
  });

  testWidgets('full availability without a price stays on the form', (
    tester,
  ) async {
    await pumpDetailsPage(tester);

    await tester.tap(find.text('متوفر'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ارسال العرض'));
    await tester.tap(find.text('ارسال العرض'));
    await tester.pumpAndSettle();

    expect(find.text('السعر مطلوب عند توفر الروشتة كاملة.'), findsOneWidget);
    expect(find.text('تم إرسال ردك'), findsNothing);
  });

  testWidgets('a valid full offer shows the success view', (tester) async {
    String? chosenOrderId;
    await pumpDetailsPage(
      tester,
      onOpenChosenOrder: (id) => chosenOrderId = id,
    );

    await tester.tap(find.text('متوفر'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'السعر بالجنية المصري'),
      '250',
    );
    await tester.ensureVisible(find.text('ارسال العرض'));
    await tester.tap(find.text('ارسال العرض'));
    await tester.pumpAndSettle();

    expect(find.text('تم إرسال ردك'), findsOneWidget);
    final successMessage = find.text(
      'في انتظار اختيار المريض. إذا اختار صيدليتك ستصلك بياناته وروشتته وعنوانه.',
    );
    expect(successMessage, findsOneWidget);

    // Screen 04 metrics: headingSmall title, 40dp message→primary gap,
    // 16dp primary→text-link gap, both links at the 48dp large size.
    final successTitle = tester.widget<Text>(find.text('تم إرسال ردك'));
    expect(successTitle.style?.fontSize, AppTypography.headingSmall.fontSize);
    expect(
      successTitle.style?.fontWeight,
      AppTypography.headingSmall.fontWeight,
    );
    final messageRect = tester.getRect(successMessage);
    final viewRequest = find.ancestor(
      of: find.text('عرض الطلب'),
      matching: find.byType(AppButton),
    );
    final viewRect = tester.getRect(viewRequest);
    final backToOffers = find.ancestor(
      of: find.text('العودة للعروض'),
      matching: find.byType(AppButton),
    );
    final backRect = tester.getRect(backToOffers);
    expect(viewRect.top - messageRect.bottom, AppSpacing.xxxl);
    expect(viewRect.height, AppDimensions.buttonHeightLarge);
    expect(backRect.top - viewRect.bottom, AppSpacing.md);
    expect(tester.widget<AppButton>(backToOffers).size, AppButtonSize.large);

    await tester.tap(find.text('عرض الطلب'));
    expect(chosenOrderId, 'req-001');
  });

  testWidgets('the success view back action uses the router back', (
    tester,
  ) async {
    var backCalls = 0;
    await pumpDetailsPage(tester, onBack: () => backCalls++);

    await tester.tap(find.text('متوفر'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'السعر بالجنية المصري'),
      '250',
    );
    await tester.ensureVisible(find.text('ارسال العرض'));
    await tester.tap(find.text('ارسال العرض'));
    await tester.pumpAndSettle();

    expect(find.text('تم إرسال ردك'), findsOneWidget);
    await tester.tap(find.text('العودة للعروض'));
    await tester.pumpAndSettle();

    expect(backCalls, 1);
  });

  testWidgets('a failed send shows the error view and retry keeps the data', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator.registerSingleton<PatientRequestRepository>(
      _FailFirstSendRepository(MockPatientRequestRepository()),
    );
    registerPatientRequestModule();

    await pumpDetailsPage(tester);

    await tester.tap(find.text('متوفر'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'السعر بالجنية المصري'),
      '250',
    );
    await tester.ensureVisible(find.text('ارسال العرض'));
    await tester.tap(find.text('ارسال العرض'));
    await tester.pumpAndSettle();

    expect(find.text('فشل ارسال الرد'), findsOneWidget);
    final errorMessage = find.text(
      'حصلت مشكلة واحنا بنبعت ردك. جرب تاني، وهتكمل من حيث وقفت.',
    );
    expect(errorMessage, findsOneWidget);

    // Screen 05 metrics: headingSmall title, 40dp message→retry gap,
    // 16dp retry→cancel gap, and a small (32dp) cancel text button.
    final errorTitle = tester.widget<Text>(find.text('فشل ارسال الرد'));
    expect(errorTitle.style?.fontSize, AppTypography.headingSmall.fontSize);
    expect(errorTitle.style?.fontWeight, AppTypography.headingSmall.fontWeight);
    final messageRect = tester.getRect(errorMessage);
    final retry = find.ancestor(
      of: find.text('اعادة المحاولة'),
      matching: find.byType(AppButton),
    );
    final retryRect = tester.getRect(retry);
    final cancel = find.ancestor(
      of: find.text('إلغاء'),
      matching: find.byType(AppButton),
    );
    final cancelRect = tester.getRect(cancel);
    expect(retryRect.top - messageRect.bottom, AppSpacing.xxxl);
    expect(retryRect.height, AppDimensions.buttonHeightLarge);
    expect(cancelRect.top - retryRect.bottom, AppSpacing.md);
    expect(tester.widget<AppButton>(cancel).size, AppButtonSize.small);

    // Retry resubmits with the entered price still in place; the fake
    // repository only fails the first attempt, so it now succeeds.
    await tester.tap(find.text('اعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(find.text('فشل ارسال الرد'), findsNothing);
    expect(find.text('تم إرسال ردك'), findsOneWidget);
  });

  testWidgets('a price on a partial offer says prices are not allowed there', (
    tester,
  ) async {
    final cubit = SendOfferCubit(
      MockPatientRequestRepository(),
      requestId: 'req-001',
    );
    await resetDependencies();
    serviceLocator.registerSingleton<PatientRequestRepository>(
      MockPatientRequestRepository(),
    );
    serviceLocator.registerFactoryParam<SendOfferCubit, String, void>(
      (_, _) => cubit,
    );

    await pumpDetailsPage(tester);

    await tester.tap(find.text('جزئي'));
    await tester.pumpAndSettle();
    cubit.setPriceText('100');
    await tester.ensureVisible(find.text('ارسال العرض'));
    await tester.tap(find.text('ارسال العرض'));
    await tester.pumpAndSettle();

    expect(find.text('السعر يظهر فقط عند توفر الروشتة كاملة.'), findsOneWidget);
    expect(find.text('السعر مطلوب عند توفر الروشتة كاملة.'), findsNothing);
  });

  test('the price-not-allowed message exists in Arabic and English', () async {
    final arabic = await loadLocalizations(const Locale('ar'));
    final english = await loadLocalizations(const Locale('en'));

    expect(
      arabic.priceNotAllowedMessage,
      'السعر يظهر فقط عند توفر الروشتة كاملة.',
    );
    expect(
      english.priceNotAllowedMessage,
      'A price is shown only when the full prescription is available.',
    );
  });

  Future<void> registerRepository(PatientRequestRepository repository) async {
    await resetDependencies();
    serviceLocator.registerSingleton<PatientRequestRepository>(repository);
    registerPatientRequestModule();
  }

  Future<void> pumpDetailsAt(WidgetTester tester, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      testHarness(
        PatientRequestDetailsPage(
          requestId: 'req-001',
          onOpenChosenOrder: (_) {},
        ),
        freshApp: true,
      ),
    );
  }

  testWidgets('loading shows the skeleton form, loaded shows none', (
    tester,
  ) async {
    final repository = _PendingRepository();
    await registerRepository(repository);

    await pumpDetailsAt(tester, 390);
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(find.byType(AppCard), findsWidgets);

    repository.gate.complete(
      await MockPatientRequestRepository().fetchRequestDetails('req-001'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text('الروشتة المرفقة'), findsOneWidget);
  });

  testWidgets('error shows no skeleton and retry returns to it', (
    tester,
  ) async {
    final repository = _FailThenPendingRepository();
    await registerRepository(repository);

    await pumpDetailsAt(tester, 390);
    await tester.pumpAndSettle();

    final l10n = await loadLocalizations(const Locale('ar'));
    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text(l10n.actionRetry), findsOneWidget);

    await tester.tap(find.text(l10n.actionRetry));
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);

    repository.gate.complete(
      await MockPatientRequestRepository().fetchRequestDetails('req-001'),
    );
    await tester.pumpAndSettle();
  });

  for (final width in <double>[360, 375]) {
    testWidgets('skeleton prescription card matches loaded height at $width', (
      tester,
    ) async {
      Future<double> cardHeight(PatientRequestRepository repository) async {
        await registerRepository(repository);
        await pumpDetailsAt(tester, width);
        await tester.pump();
        return tester.getSize(find.byType(AppCard).first).height;
      }

      final pending = _PendingRepository();
      final skeletonHeight = await cardHeight(pending);
      pending.gate.complete(
        await MockPatientRequestRepository().fetchRequestDetails('req-001'),
      );

      final loadedHeight = await cardHeight(MockPatientRequestRepository());

      expect(skeletonHeight, closeTo(loadedHeight, 2));
    });
  }
}
