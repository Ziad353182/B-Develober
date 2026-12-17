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
import 'package:pharmacist_app/features/patient_request/presentation/cubits/patient_request_list/patient_request_list_cubit.dart';
import 'package:pharmacist_app/features/patient_request/presentation/pages/patient_request_list_page.dart';

import '../../../support/test_harness.dart';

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

/// Two new requests at or past their deadline, pinning the expired badge.
final class _ExpiredRepository implements PatientRequestRepository {
  @override
  Future<Result<List<PatientRequest>>> fetchRequests({
    RequestStatus? status,
  }) async {
    final now = MockPatientRequestRepository.seededNow;
    return Success(<PatientRequest>[
      PatientRequest(
        id: 'req-exp-1',
        createdAt: now.subtract(const Duration(minutes: 30)),
        responseDeadline: now.subtract(const Duration(minutes: 1)),
        area: 'مدينة نصر',
        distanceKm: 1.8,
        status: RequestStatus.newRequest,
      ),
      PatientRequest(
        id: 'req-exp-2',
        createdAt: now.subtract(const Duration(minutes: 5)),
        responseDeadline: now,
        area: 'المعادي',
        distanceKm: 3.4,
        status: RequestStatus.newRequest,
      ),
    ]);
  }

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

/// Requests whose distances cannot be shown as they are: negative, NaN and
/// infinite. The cards must read every one of them as zero metres.
final class _BadDistanceRepository implements PatientRequestRepository {
  @override
  Future<Result<List<PatientRequest>>> fetchRequests({
    RequestStatus? status,
  }) async {
    final now = MockPatientRequestRepository.seededNow;
    PatientRequest request(String id, double distanceKm) => PatientRequest(
      id: id,
      createdAt: now.subtract(const Duration(minutes: 5)),
      responseDeadline: now.add(const Duration(minutes: 42)),
      area: 'مدينة نصر',
      distanceKm: distanceKm,
      status: RequestStatus.newRequest,
    );
    return Success(<PatientRequest>[
      request('req-neg', -1.5),
      request('req-nan', double.nan),
      request('req-inf', double.infinity),
    ]);
  }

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

/// Thirty requests, so the tail sits well below the fold.
final class _ManyRequestsRepository implements PatientRequestRepository {
  @override
  Future<Result<List<PatientRequest>>> fetchRequests({
    RequestStatus? status,
  }) async {
    final now = MockPatientRequestRepository.seededNow;
    return Success(<PatientRequest>[
      for (var i = 1; i <= 30; i++)
        PatientRequest(
          id: 'req-${i.toString().padLeft(3, '0')}',
          createdAt: now.subtract(Duration(minutes: i)),
          responseDeadline: now.add(const Duration(minutes: 42)),
          area: 'مدينة نصر',
          distanceKm: 1.8,
          status: RequestStatus.newRequest,
        ),
    ]);
  }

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

/// Requests whose arrival is minutes, hours and days old, pinning each
/// relative label the card can show.
final class _AgedRepository implements PatientRequestRepository {
  @override
  Future<Result<List<PatientRequest>>> fetchRequests({
    RequestStatus? status,
  }) async {
    final now = MockPatientRequestRepository.seededNow;
    PatientRequest request(String id, Duration age) => PatientRequest(
      id: id,
      createdAt: now.subtract(age),
      responseDeadline: now.add(const Duration(minutes: 42)),
      area: 'مدينة نصر',
      distanceKm: 1.8,
      status: RequestStatus.delivered,
    );
    return Success(<PatientRequest>[
      request('req-min', const Duration(minutes: 40)),
      request('req-hours', const Duration(hours: 5)),
      request('req-days', const Duration(days: 3)),
    ]);
  }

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

/// Never answers until the test completes [gate], so loading stays.
final class _PendingRepository implements PatientRequestRepository {
  final Completer<Result<List<PatientRequest>>> gate =
      Completer<Result<List<PatientRequest>>>();

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      gate.future;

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

/// Fails the first load, then stays pending: retry must show loading again.
final class _FailThenPendingRepository implements PatientRequestRepository {
  final Completer<Result<List<PatientRequest>>> gate =
      Completer<Result<List<PatientRequest>>>();
  int calls = 0;

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({
    RequestStatus? status,
  }) async {
    calls++;
    if (calls == 1) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'mock failure'),
      );
    }
    return gate.future;
  }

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpListPage(
    WidgetTester tester, {
    ValueChanged<String>? onReviewRequest,
    double width = 390,
    double height = 900,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        PatientRequestListPage(onReviewRequest: onReviewRequest ?? (_) {}),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() async {
    await resetDependencies();
    registerPatientRequestModule();
    // The module ticks on the device clock; widget tests pin the seeded
    // clock and a ticker that never fires, so pumpAndSettle can settle.
    await serviceLocator.unregister<PatientRequestListCubit>();
    serviceLocator.registerFactory<PatientRequestListCubit>(
      () => PatientRequestListCubit(
        serviceLocator<PatientRequestRepository>(),
        clock: () => MockPatientRequestRepository.seededNow,
        tickInterval: const Duration(hours: 1),
      ),
    );
  });

  tearDown(() async {
    await resetDependencies();
  });

  testWidgets('shows the title and filter chips with all selected', (
    tester,
  ) async {
    await pumpListPage(tester);

    expect(find.text('طلبات روشتة'), findsOneWidget);
    expect(find.text('الكل'), findsOneWidget);
    expect(find.text('جديدة'), findsOneWidget);
    expect(find.text('تم التسليم'), findsOneWidget);
    expect(find.text('ملغي'), findsOneWidget);

    final selectedChip = tester.widget<Text>(find.text('الكل'));
    expect(selectedChip.style?.color, AppColors.textOnDark);
    final unselectedChip = tester.widget<Text>(find.text('جديدة'));
    expect(unselectedChip.style?.color, AppColors.textAccent);
  });

  testWidgets('filter chips keep a full 48dp tap target', (tester) async {
    await pumpListPage(tester);

    final chip = find.ancestor(
      of: find.text('الكل'),
      matching: find.byType(InkWell),
    );
    final size = tester.getSize(chip);
    expect(size.height, greaterThanOrEqualTo(48), reason: 'chip: $size');
    expect(size.width, greaterThanOrEqualTo(48), reason: 'chip: $size');
  });

  testWidgets('page metrics match the export at 375', (tester) async {
    await pumpListPage(tester, width: 375);

    // The router shell owns the 16dp page margin; a second one here doubled it.
    final scaffold = tester.widget<AppScaffold>(find.byType(AppScaffold));
    expect(scaffold.applyHorizontalPadding, isFalse);

    Finder chip(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(InkWell));

    final all = tester.getRect(chip('الكل'));
    final newlyAdded = tester.getRect(chip('جديدة'));
    expect(all.height, AppDimensions.minTapTarget);
    expect(all.left - newlyAdded.right, AppSpacing.sm);

    // The 32dp painted pill sits inside the 48dp tap target.
    final paintedPill = find.descendant(
      of: chip('الكل'),
      matching: find.byType(Container),
    );
    expect(tester.getSize(paintedPill.last).height, 32);

    final cards = find.byType(AppCard);
    final first = tester.getRect(cards.at(0));
    final second = tester.getRect(cards.at(1));
    expect(second.top - first.bottom, AppSpacing.md);

    final review = find.ancestor(
      of: find.text('راجع الروشتة').first,
      matching: find.byType(AppButton),
    );
    expect(tester.widget<AppButton>(review).size, AppButtonSize.medium);

    final thumbnail = tester.getRect(find.byType(AppNetworkImage).first);
    expect(thumbnail.size, const Size(48, 52));
  });

  testWidgets('loaded cards show number, area, distance, since and countdown', (
    tester,
  ) async {
    await pumpListPage(tester);

    expect(find.text('طلب دواء req-001'), findsOneWidget);
    expect(find.text('مدينة نصر · يبعد 1.8 كم'), findsOneWidget);
    expect(find.text('منذ 28 دقيقة'), findsOneWidget);
    expect(find.text('متبقي 42:00 د'), findsOneWidget);

    expect(find.text('طلب دواء req-002'), findsOneWidget);
    expect(find.text('المعادي · يبعد 3.4 كم'), findsOneWidget);
    expect(find.text('منذ 12 دقيقة'), findsOneWidget);
    expect(find.text('متبقي 18:00 د'), findsOneWidget);
  });

  testWidgets('filter chips narrow the list', (tester) async {
    await pumpListPage(tester);

    await tester.tap(find.text('جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('راجع الروشتة'), findsNWidgets(2));

    await tester.tap(find.text('تم التسليم'));
    await tester.pumpAndSettle();
    expect(find.text('راجع الروشتة'), findsOneWidget);
    expect(find.text('مصر الجديدة · يبعد 5.1 كم'), findsOneWidget);
    expect(find.text('انتهى وقت الرد'), findsNothing);

    await tester.ensureVisible(find.text('ملغي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ملغي'));
    await tester.pumpAndSettle();
    expect(find.text('راجع الروشتة'), findsOneWidget);
    expect(find.text('شبرا · يبعد 2.7 كم'), findsOneWidget);

    await tester.ensureVisible(find.text('الكل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();
    expect(find.text('راجع الروشتة'), findsNWidgets(4));
  });

  testWidgets('tapping review reports the request id', (tester) async {
    String? reviewedId;
    await pumpListPage(tester, onReviewRequest: (id) => reviewedId = id);

    await tester.tap(find.text('راجع الروشتة').first);
    expect(reviewedId, 'req-001');
  });

  testWidgets('an empty result shows the designed empty state', (tester) async {
    await resetDependencies();
    serviceLocator
      ..registerSingleton<PatientRequestRepository>(_EmptyRepository())
      ..registerFactory<PatientRequestListCubit>(
        () => PatientRequestListCubit(
          serviceLocator<PatientRequestRepository>(),
          clock: () => MockPatientRequestRepository.seededNow,
          tickInterval: const Duration(hours: 1),
        ),
      );

    await pumpListPage(tester);

    expect(find.text('لم يتم ارسال طلبات بعد!'), findsOneWidget);
    expect(
      find.text('أول ما مريض يبعتلك روشتة، هتلاقي طلبه هنا.'),
      findsOneWidget,
    );
    expect(find.text('راجع الروشتة'), findsNothing);
  });

  testWidgets(
    'an expired new request shows the expired badge, not a countdown',
    (tester) async {
      await resetDependencies();
      serviceLocator
        ..registerSingleton<PatientRequestRepository>(_ExpiredRepository())
        ..registerFactory<PatientRequestListCubit>(
          () => PatientRequestListCubit(
            serviceLocator<PatientRequestRepository>(),
            clock: () => MockPatientRequestRepository.seededNow,
            tickInterval: const Duration(hours: 1),
          ),
        );

      await pumpListPage(tester);

      // One deadline already past, one expiring exactly now: both are expired.
      expect(find.text('انتهى وقت الرد'), findsNWidgets(2));
      expect(find.textContaining('متبقي'), findsNothing);

      // The 26dp pill hugs its label inside the header Wrap instead of
      // stretching across the whole card as an empty banner.
      final badge = find
          .ancestor(
            of: find.text('انتهى وقت الرد').first,
            matching: find.byType(Container),
          )
          .first;
      final badgeSize = tester.getSize(badge);
      expect(badgeSize.height, 26);
      expect(badgeSize.width, lessThan(200));
    },
  );

  testWidgets('negative and non-finite distances read as zero on the card', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator
      ..registerSingleton<PatientRequestRepository>(_BadDistanceRepository())
      ..registerFactory<PatientRequestListCubit>(
        () => PatientRequestListCubit(
          serviceLocator<PatientRequestRepository>(),
          clock: () => MockPatientRequestRepository.seededNow,
          tickInterval: const Duration(hours: 1),
        ),
      );

    await pumpListPage(tester);

    expect(find.text('مدينة نصر · يبعد 0 متر'), findsNWidgets(3));
    expect(find.textContaining('-1,500'), findsNothing);
    expect(find.textContaining('NaN'), findsNothing);
    expect(find.textContaining('∞'), findsNothing);
    expect(find.textContaining('Infinity'), findsNothing);
  });

  testWidgets('arrival labels switch from minutes to hours and days', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator
      ..registerSingleton<PatientRequestRepository>(_AgedRepository())
      ..registerFactory<PatientRequestListCubit>(
        () => PatientRequestListCubit(
          serviceLocator<PatientRequestRepository>(),
          clock: () => MockPatientRequestRepository.seededNow,
          tickInterval: const Duration(hours: 1),
        ),
      );

    await pumpListPage(tester);

    expect(find.text('منذ 40 دقيقة'), findsOneWidget);
    expect(find.text('منذ 5 ساعات'), findsOneWidget);
    expect(find.text('منذ 3 أيام'), findsOneWidget);
    expect(find.textContaining('4320'), findsNothing);
    expect(find.textContaining('300 دقيقة'), findsNothing);
  });

  testWidgets('a long request list builds only the visible cards', (
    tester,
  ) async {
    await resetDependencies();
    serviceLocator
      ..registerSingleton<PatientRequestRepository>(_ManyRequestsRepository())
      ..registerFactory<PatientRequestListCubit>(
        () => PatientRequestListCubit(
          serviceLocator<PatientRequestRepository>(),
          clock: () => MockPatientRequestRepository.seededNow,
          tickInterval: const Duration(hours: 1),
        ),
      );

    await pumpListPage(tester);

    expect(find.text('طلب دواء req-001'), findsOneWidget);
    // The last card is far below the fold and was never built.
    expect(find.text('طلب دواء req-030'), findsNothing);
  });

  testWidgets('a failed load shows the error state with retry', (tester) async {
    await resetDependencies();
    serviceLocator
      ..registerSingleton<PatientRequestRepository>(
        MockPatientRequestRepository(simulateFailure: true),
      )
      ..registerFactory<PatientRequestListCubit>(
        () => PatientRequestListCubit(
          serviceLocator<PatientRequestRepository>(),
          clock: () => MockPatientRequestRepository.seededNow,
          tickInterval: const Duration(hours: 1),
        ),
      );

    await pumpListPage(tester);

    expect(find.text('حدث خطأ ما'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });

  Future<void> registerRepository(
    WidgetTester tester,
    PatientRequestRepository repository,
  ) async {
    await resetDependencies();
    serviceLocator
      ..registerSingleton<PatientRequestRepository>(repository)
      ..registerFactory<PatientRequestListCubit>(
        () => PatientRequestListCubit(
          serviceLocator<PatientRequestRepository>(),
          clock: () => MockPatientRequestRepository.seededNow,
          tickInterval: const Duration(hours: 1),
        ),
      );
  }

  testWidgets('loading shows skeleton cards, loaded shows none', (
    tester,
  ) async {
    final repository = _PendingRepository();
    await registerRepository(tester, repository);

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(PatientRequestListPage(onReviewRequest: (_) {})),
    );
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(find.byType(AppCard), findsWidgets);

    repository.gate.complete(
      await MockPatientRequestRepository().fetchRequests(),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text('طلب دواء req-001'), findsOneWidget);
  });

  testWidgets('error shows no skeleton and retry returns to it', (
    tester,
  ) async {
    final repository = _FailThenPendingRepository();
    await registerRepository(tester, repository);

    await pumpListPage(tester);

    expect(find.byType(AppSkeleton), findsNothing);
    expect(find.text('إعادة المحاولة'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);

    repository.gate.complete(const Success(<PatientRequest>[]));
    await tester.pumpAndSettle();
  });

  for (final width in <double>[360, 375]) {
    testWidgets('skeleton cards match loaded card height at $width', (
      tester,
    ) async {
      Future<double> firstCardHeight(
        PatientRequestRepository repository,
      ) async {
        await registerRepository(tester, repository);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(
          testHarness(
            PatientRequestListPage(onReviewRequest: (_) {}),
            freshApp: true,
          ),
        );
        await tester.pump();
        return tester.getSize(find.byType(AppCard).first).height;
      }

      final pending = _PendingRepository();
      final skeletonHeight = await firstCardHeight(pending);
      pending.gate.complete(const Success(<PatientRequest>[]));

      final loadedHeight = await firstCardHeight(
        MockPatientRequestRepository(),
      );
      expect(skeletonHeight, closeTo(loadedHeight, 2));
    });
  }
}
