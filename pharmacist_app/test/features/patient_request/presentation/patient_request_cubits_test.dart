import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/patient_request/data/mock_patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request_rules.dart';
import 'package:pharmacist_app/features/patient_request/presentation/cubits/chosen_order/chosen_order_cubit.dart';
import 'package:pharmacist_app/features/patient_request/presentation/cubits/patient_request_list/patient_request_list_cubit.dart';
import 'package:pharmacist_app/features/patient_request/presentation/cubits/send_offer/send_offer_cubit.dart';

/// Records log lines so tests can prove failures are logged and safe.
final class _RecordingLogger implements AppLogger {
  final List<String> warnings = <String>[];
  final List<String> infos = <String>[];

  @override
  void debug(String message, {Object? context}) {}

  @override
  void info(String message, {Object? context}) => infos.add(message);

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      warnings.add(message);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}

/// Counts advance calls so a test can prove a refused transition never
/// reached the repository.
final class _AdvanceCountingRepository implements PatientRequestRepository {
  final PatientRequestRepository _delegate = MockPatientRequestRepository();

  int advanceCallCount = 0;

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) {
    advanceCallCount += 1;
    return _delegate.advanceOrderStatus(requestId, nextStatus);
  }

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      _delegate.fetchRequests(status: status);

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      _delegate.fetchRequestDetails(requestId);

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      _delegate.sendOffer(offer);

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) =>
      _delegate.fetchChosenOrder(requestId);

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) =>
      _delegate.fetchChatMessages(requestId);

  @override
  Future<Result<ChatMessage>> sendChatMessage(String requestId, String body) =>
      _delegate.sendChatMessage(requestId, body);
}

/// Holds the first list fetch behind a gate so a newer load can finish
/// first; the stale response must not overwrite it.
final class _OutOfOrderListRepository implements PatientRequestRepository {
  final PatientRequestRepository _delegate = MockPatientRequestRepository();
  final Completer<void> _firstGate = Completer<void>();
  int _fetchCount = 0;

  void releaseStale() => _firstGate.complete();

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({
    RequestStatus? status,
  }) async {
    _fetchCount += 1;
    if (_fetchCount == 1) {
      await _firstGate.future;
    }
    return _delegate.fetchRequests(status: status);
  }

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      _delegate.fetchRequestDetails(requestId);

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      _delegate.sendOffer(offer);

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

/// Delegates to the seeded mock but holds sends behind a gate the test
/// releases, so a second concurrent call is observable.
final class _GatedPatientRepository implements PatientRequestRepository {
  _GatedPatientRepository(this._delegate);

  final PatientRequestRepository _delegate;
  final Completer<void> _sendGate = Completer<void>();
  final Completer<void> _advanceGate = Completer<void>();
  final Completer<void> _chatGate = Completer<void>();

  int sendOfferCallCount = 0;
  int advanceCallCount = 0;
  int chatCallCount = 0;

  void releaseSend() => _sendGate.complete();
  void releaseAdvance() => _advanceGate.complete();
  void releaseChat() => _chatGate.complete();

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) async {
    sendOfferCallCount += 1;
    await _sendGate.future;
    return _delegate.sendOffer(offer);
  }

  @override
  Future<Result<ChosenOrder>> advanceOrderStatus(
    String requestId,
    RequestStatus nextStatus,
  ) async {
    advanceCallCount += 1;
    await _advanceGate.future;
    return _delegate.advanceOrderStatus(requestId, nextStatus);
  }

  @override
  Future<Result<ChatMessage>> sendChatMessage(
    String requestId,
    String body,
  ) async {
    chatCallCount += 1;
    await _chatGate.future;
    return _delegate.sendChatMessage(requestId, body);
  }

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      _delegate.fetchRequests(status: status);

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) =>
      _delegate.fetchRequestDetails(requestId);

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) =>
      _delegate.fetchChosenOrder(requestId);

  @override
  Future<Result<List<ChatMessage>>> fetchChatMessages(String requestId) =>
      _delegate.fetchChatMessages(requestId);
}

/// Holds the first details/order fetch behind a gate so a second load can
/// finish first; the stale response must not overwrite it.
final class _OutOfOrderDetailsRepository implements PatientRequestRepository {
  _OutOfOrderDetailsRepository({
    required this.firstDetails,
    required this.secondDetails,
    this.firstOrder,
    this.secondOrder,
  });

  final PatientRequest firstDetails;
  final PatientRequest secondDetails;
  final ChosenOrder? firstOrder;
  final ChosenOrder? secondOrder;
  final PatientRequestRepository _delegate = MockPatientRequestRepository();
  final Completer<void> _gate = Completer<void>();
  int _detailsCalls = 0;
  int _orderCalls = 0;

  void releaseStale() => _gate.complete();

  @override
  Future<Result<PatientRequest>> fetchRequestDetails(String requestId) async {
    final call = ++_detailsCalls;
    if (call == 1) {
      await _gate.future;
    }
    return Success(call == 1 ? firstDetails : secondDetails);
  }

  @override
  Future<Result<ChosenOrder>> fetchChosenOrder(String requestId) async {
    final call = ++_orderCalls;
    if (call == 1) {
      await _gate.future;
    }
    return Success((call == 1 ? firstOrder : secondOrder)!);
  }

  @override
  Future<Result<List<PatientRequest>>> fetchRequests({RequestStatus? status}) =>
      _delegate.fetchRequests(status: status);

  @override
  Future<Result<PharmacistOffer>> sendOffer(PharmacistOffer offer) =>
      _delegate.sendOffer(offer);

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

PatientRequest _detailsAt(String area) => PatientRequest(
  id: 'req-001',
  createdAt: MockPatientRequestRepository.seededNow,
  responseDeadline: MockPatientRequestRepository.seededNow.add(
    const Duration(minutes: 42),
  ),
  area: area,
  distanceKm: 1.8,
  status: RequestStatus.newRequest,
);

ChosenOrder _orderFor(String patientName) => ChosenOrder(
  request: _detailsAt('منطقة').copyWith(status: RequestStatus.chosen),
  patientName: patientName,
  patientPhone: '0100',
  patientAddress: 'عنوان المريض',
  latitude: 30,
  longitude: 31,
  timeline: <OrderTimelineEntry>[
    OrderTimelineEntry(
      status: RequestStatus.chosen,
      at: MockPatientRequestRepository.seededNow,
    ),
  ],
);

void main() {
  group('PatientRequestListCubit', () {
    test('load emits loading then loaded with new requests', () async {
      final cubit = PatientRequestListCubit(
        MockPatientRequestRepository(),
        clock: () => MockPatientRequestRepository.seededNow,
      );
      addTearDown(cubit.close);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder(<Object>[
          isA<PatientRequestListLoading>(),
          isA<PatientRequestListLoaded>(),
        ]),
      );
      await cubit.load(status: RequestStatus.newRequest);
      await expectation;

      final state = cubit.state as PatientRequestListLoaded;
      expect(state.requests, hasLength(2));
      expect(state.statusFilter, RequestStatus.newRequest);
    });

    test('remainingFor uses the injected clock', () async {
      final cubit = PatientRequestListCubit(
        MockPatientRequestRepository(),
        clock: () => MockPatientRequestRepository.seededNow,
      );
      addTearDown(cubit.close);
      await cubit.load(status: RequestStatus.newRequest);

      final state = cubit.state as PatientRequestListLoaded;
      expect(
        cubit.remainingFor(state.requests.first),
        const Duration(minutes: 42),
      );
      expect(cubit.hasExpired(state.requests.first), isFalse);
    });

    test('filter with no matches emits the empty state', () async {
      final cubit = PatientRequestListCubit(MockPatientRequestRepository());
      addTearDown(cubit.close);

      await cubit.filterByStatus(RequestStatus.preparing);

      final state = cubit.state;
      expect(state, isA<PatientRequestListEmpty>());
      expect(
        (state as PatientRequestListEmpty).statusFilter,
        RequestStatus.preparing,
      );
    });

    test('load without filter returns every seeded request', () async {
      final cubit = PatientRequestListCubit(MockPatientRequestRepository());
      addTearDown(cubit.close);

      await cubit.load();

      expect((cubit.state as PatientRequestListLoaded).requests, hasLength(4));
    });

    test(
      'repository failure emits the error state keeping the filter',
      () async {
        final cubit = PatientRequestListCubit(
          MockPatientRequestRepository(simulateFailure: true),
        );
        addTearDown(cubit.close);

        await cubit.load(status: RequestStatus.delivered);

        final state = cubit.state as PatientRequestListError;
        expect(state.failure, isA<UnexpectedFailure>());
        expect(state.statusFilter, RequestStatus.delivered);
      },
    );

    test(
      'a stale load finishing last does not overwrite the newer one',
      () async {
        final repository = _OutOfOrderListRepository();
        final cubit = PatientRequestListCubit(
          repository,
          clock: () => MockPatientRequestRepository.seededNow,
          tickInterval: const Duration(hours: 1),
        );
        addTearDown(cubit.close);

        final stale = cubit.load(status: RequestStatus.delivered);
        final fresh = cubit.load(status: RequestStatus.newRequest);
        await fresh;
        repository.releaseStale();
        await stale;

        final state = cubit.state as PatientRequestListLoaded;
        expect(state.statusFilter, RequestStatus.newRequest);
      },
    );

    test(
      'tick re-emits loaded at the advanced clock and expiry flips',
      () async {
        var now = MockPatientRequestRepository.seededNow;
        final cubit = PatientRequestListCubit(
          MockPatientRequestRepository(),
          clock: () => now,
          tickInterval: const Duration(hours: 1),
        );
        addTearDown(cubit.close);
        await cubit.load(status: RequestStatus.newRequest);

        final loaded = cubit.state as PatientRequestListLoaded;
        expect(loaded.now, now);
        expect(cubit.hasExpired(loaded.requests.first), isFalse);
        expect(
          cubit.remainingFor(loaded.requests.first),
          const Duration(minutes: 42),
        );

        now = now.add(const Duration(minutes: 43));
        cubit.tick();

        final ticked = cubit.state as PatientRequestListLoaded;
        expect(ticked.now, now);
        expect(cubit.hasExpired(ticked.requests.first), isTrue);
        expect(
          cubit.remainingFor(ticked.requests.first),
          const Duration(minutes: -1),
        );
      },
    );

    test('a failed load is logged as a warning', () async {
      final logger = _RecordingLogger();
      final cubit = PatientRequestListCubit(
        MockPatientRequestRepository(simulateFailure: true),
        logger: logger,
      );
      addTearDown(cubit.close);

      await cubit.load(status: RequestStatus.delivered);

      expect(logger.warnings, hasLength(1));
      expect(logger.warnings.single, contains('delivered'));
    });

    test('retry reloads the last status filter', () async {
      final cubit = PatientRequestListCubit(MockPatientRequestRepository());
      addTearDown(cubit.close);
      await cubit.load(status: RequestStatus.delivered);

      await cubit.retry();

      final state = cubit.state as PatientRequestListLoaded;
      expect(state.statusFilter, RequestStatus.delivered);
      expect(state.requests.single.id, 'req-003');
    });
  });

  group('SendOfferCubit', () {
    test('full offer with price and note submits successfully', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.full)
        ..setPriceText('250')
        ..setNote('متوفر كاملا اليوم');
      await cubit.submit();

      final state = cubit.state as SendOfferSuccess;
      expect(state.offer.availability, Availability.full);
      expect(state.offer.totalPrice, 250);
      expect(state.offer.note, 'متوفر كاملا اليوم');
      expect(repository.sentOffers, hasLength(1));
    });

    test('offer note is stored trimmed', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.full)
        ..setPriceText('250')
        ..setNote('  متوفر كاملا اليوم  ');
      await cubit.submit();

      final state = cubit.state as SendOfferSuccess;
      expect(state.offer.note, 'متوفر كاملا اليوم');
      expect(repository.sentOffers.single.note, 'متوفر كاملا اليوم');
    });

    test('a blank-after-trim offer note is stored as null', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.partial)
        ..setNote('   ');
      await cubit.submit();

      final state = cubit.state as SendOfferSuccess;
      expect(state.offer.note, isNull);
    });

    test('full offer without price fails validation and is not sent', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit.selectAvailability(Availability.full);
      await cubit.submit();

      final state = cubit.state as SendOfferFailure;
      expect(state.violation, OfferPriceViolation.missingTotalPrice);
      expect(repository.sentOffers, isEmpty);
    });

    test('switching to partial keeps the entered price and flags it', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.full)
        ..setPriceText('100')
        ..selectAvailability(Availability.partial);
      await cubit.submit();

      final state = cubit.state as SendOfferFailure;
      expect(state.violation, OfferPriceViolation.unexpectedTotalPrice);
      expect(state.availability, Availability.partial);
      expect(state.priceText, '100');
      expect(repository.sentOffers, isEmpty);
    });

    test('an overlong digit price is rejected and never sent', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.full)
        ..setPriceText('9' * 400);
      await cubit.submit();

      final state = cubit.state as SendOfferFailure;
      expect(state.violation, OfferPriceViolation.nonPositiveTotalPrice);
      expect(repository.sentOffers, isEmpty);
    });

    test('an Infinity price text is rejected and never sent', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.full)
        ..setPriceText('Infinity');
      await cubit.submit();

      final state = cubit.state as SendOfferFailure;
      expect(state.violation, OfferPriceViolation.nonPositiveTotalPrice);
      expect(repository.sentOffers, isEmpty);
    });

    test('partial offer without price submits with its note', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.partial)
        ..setNote('متوفر نصف الأصناف فقط');
      await cubit.submit();

      final state = cubit.state as SendOfferSuccess;
      expect(state.offer.totalPrice, isNull);
      expect(state.offer.note, 'متوفر نصف الأصناف فقط');
    });

    test(
      'non numeric price keeps entered data and retry can succeed',
      () async {
        final repository = MockPatientRequestRepository();
        final cubit = SendOfferCubit(repository, requestId: 'req-002');
        addTearDown(cubit.close);

        cubit
          ..selectAvailability(Availability.full)
          ..setPriceText('abc')
          ..setNote('ملاحظة محفوظة');
        await cubit.submit();

        final failed = cubit.state as SendOfferFailure;
        expect(failed.failure, isA<ValidationFailure>());
        expect(failed.priceText, 'abc');
        expect(failed.note, 'ملاحظة محفوظة');

        cubit.setPriceText('200');
        await cubit.retry();

        final retried = cubit.state as SendOfferSuccess;
        expect(retried.offer.totalPrice, 200);
        expect(retried.offer.note, 'ملاحظة محفوظة');
      },
    );

    test('repository failure keeps availability, price and note', () async {
      final cubit = SendOfferCubit(
        MockPatientRequestRepository(simulateFailure: true),
        requestId: 'req-002',
      );
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.full)
        ..setPriceText('180')
        ..setNote('بيان العرض');
      await cubit.submit();

      final state = cubit.state as SendOfferFailure;
      expect(state.failure, isA<UnexpectedFailure>());
      expect(state.availability, Availability.full);
      expect(state.priceText, '180');
      expect(state.note, 'بيان العرض');
    });

    test('submit without availability fails validation', () async {
      final repository = MockPatientRequestRepository();
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      await cubit.submit();

      final state = cubit.state as SendOfferFailure;
      expect(state.failure, isA<ValidationFailure>());
      expect(repository.sentOffers, isEmpty);
    });

    test('load holds the request and returns to editing', () async {
      final cubit = SendOfferCubit(
        MockPatientRequestRepository(),
        requestId: 'req-002',
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.request?.id, 'req-002');
      expect(cubit.state, isA<SendOfferEditing>());
    });

    test('load failure emits the load error state', () async {
      final cubit = SendOfferCubit(
        MockPatientRequestRepository(simulateFailure: true),
        requestId: 'req-002',
      );
      addTearDown(cubit.close);

      await cubit.load();

      final state = cubit.state as SendOfferLoadError;
      expect(state.failure, isA<UnexpectedFailure>());
      expect(state.requestId, 'req-002');
      expect(cubit.request, isNull);
    });

    test('send outcomes are logged without price or note', () async {
      final logger = _RecordingLogger();
      final cubit = SendOfferCubit(
        MockPatientRequestRepository(simulateFailure: true),
        requestId: 'req-002',
        logger: logger,
      );
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.full)
        ..setPriceText('180')
        ..setNote('بيان سري');
      await cubit.submit();

      expect(logger.warnings, hasLength(1));
      expect(logger.warnings.single, isNot(contains('180')));
      expect(logger.warnings.single, isNot(contains('بيان سري')));

      final okLogger = _RecordingLogger();
      final okCubit = SendOfferCubit(
        MockPatientRequestRepository(),
        requestId: 'req-002',
        logger: okLogger,
      );
      addTearDown(okCubit.close);
      okCubit
        ..selectAvailability(Availability.full)
        ..setPriceText('180')
        ..setNote('بيان سري');
      await okCubit.submit();

      expect(okLogger.infos, hasLength(1));
      expect(okLogger.infos.single, isNot(contains('180')));
      expect(okLogger.infos.single, isNot(contains('بيان سري')));
    });

    test('a second submit while one is running is ignored', () async {
      final repository = _GatedPatientRepository(
        MockPatientRequestRepository(),
      );
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.partial)
        ..setNote('متوفر نصف الأصناف فقط');
      final first = cubit.submit();
      final second = cubit.submit();
      repository.releaseSend();
      await Future.wait(<Future<void>>[first, second]);

      expect(repository.sendOfferCallCount, 1);
      expect(cubit.state, isA<SendOfferSuccess>());
    });

    test('editing while a send runs cannot file a second offer', () async {
      final repository = _GatedPatientRepository(
        MockPatientRequestRepository(),
      );
      final cubit = SendOfferCubit(repository, requestId: 'req-002');
      addTearDown(cubit.close);

      cubit
        ..selectAvailability(Availability.full)
        ..setPriceText('180')
        ..setNote('طلب أول');
      final first = cubit.submit();
      cubit.setNote('طلب ثانٍ');
      expect(cubit.state, isA<SendOfferSubmitting>());
      final second = cubit.submit();
      repository.releaseSend();
      await Future.wait(<Future<void>>[first, second]);

      expect(repository.sendOfferCallCount, 1);
      final success = cubit.state as SendOfferSuccess;
      expect(success.offer.totalPrice, 180);
      expect(success.offer.note, 'طلب أول');
    });

    test('a stale details load finishing last is dropped', () async {
      final repository = _OutOfOrderDetailsRepository(
        firstDetails: _detailsAt('منطقة قديمة'),
        secondDetails: _detailsAt('منطقة جديدة'),
      );
      final cubit = SendOfferCubit(repository, requestId: 'req-001');
      addTearDown(cubit.close);

      final stale = cubit.load();
      final fresh = cubit.load();
      await fresh;
      repository.releaseStale();
      await stale;

      expect(cubit.request?.area, 'منطقة جديدة');
    });
  });

  group('ChosenOrderCubit', () {
    test('load returns the order, timeline, chat and contact reveal', () async {
      final cubit = ChosenOrderCubit(MockPatientRequestRepository());
      addTearDown(cubit.close);

      await cubit.load('req-001');

      final state = cubit.state as ChosenOrderLoaded;
      expect(state.order.currentStatus, RequestStatus.chosen);
      expect(state.order.timeline, hasLength(1));
      expect(state.messages, hasLength(3));
      expect(state.canRevealContact, isTrue);
    });

    test('a stale order load finishing last is dropped', () async {
      final repository = _OutOfOrderDetailsRepository(
        firstDetails: _detailsAt('منطقة'),
        secondDetails: _detailsAt('منطقة'),
        firstOrder: _orderFor('مريض قديم'),
        secondOrder: _orderFor('مريض جديد'),
      );
      final cubit = ChosenOrderCubit(repository);
      addTearDown(cubit.close);

      final stale = cubit.load('req-001');
      final fresh = cubit.load('req-001');
      await fresh;
      repository.releaseStale();
      await stale;

      final state = cubit.state as ChosenOrderLoaded;
      expect(state.order.patientName, 'مريض جديد');
    });

    test('advanceStatus walks the order to delivered', () async {
      final cubit = ChosenOrderCubit(MockPatientRequestRepository());
      addTearDown(cubit.close);
      await cubit.load('req-001');

      await cubit.advanceStatus();
      expect(
        (cubit.state as ChosenOrderLoaded).order.currentStatus,
        RequestStatus.preparing,
      );
      await cubit.advanceStatus();
      expect(
        (cubit.state as ChosenOrderLoaded).order.currentStatus,
        RequestStatus.readyForPickup,
      );
      await cubit.advanceStatus();

      final state = cubit.state as ChosenOrderLoaded;
      expect(state.order.currentStatus, RequestStatus.delivered);
      expect(state.order.timeline, hasLength(4));
    });

    test(
      'advanceTo a skipped step is rejected and order is unchanged',
      () async {
        final cubit = ChosenOrderCubit(MockPatientRequestRepository());
        addTearDown(cubit.close);
        await cubit.load('req-001');

        await cubit.advanceTo(RequestStatus.delivered);

        final state = cubit.state as ChosenOrderLoaded;
        expect(state.actionFailure, isA<ValidationFailure>());
        expect(state.order.currentStatus, RequestStatus.chosen);
        expect(state.order.timeline, hasLength(1));
      },
    );

    test('advanceTo a skipped step never reaches the repository', () async {
      final repository = _AdvanceCountingRepository();
      final cubit = ChosenOrderCubit(repository);
      addTearDown(cubit.close);
      await cubit.load('req-001');

      await cubit.advanceTo(RequestStatus.delivered);

      expect(repository.advanceCallCount, 0);
      final state = cubit.state as ChosenOrderLoaded;
      expect(state.order.currentStatus, RequestStatus.chosen);
      final failure = state.actionFailure as ValidationFailure;
      expect(failure.fieldErrors['nextStatus'], <String>['invalid_transition']);
    });

    test('advanceTo a reversed step never reaches the repository', () async {
      final repository = _AdvanceCountingRepository();
      final cubit = ChosenOrderCubit(repository);
      addTearDown(cubit.close);
      await cubit.load('req-001');
      await cubit.advanceStatus();
      repository.advanceCallCount = 0;

      await cubit.advanceTo(RequestStatus.chosen);

      expect(repository.advanceCallCount, 0);
      final state = cubit.state as ChosenOrderLoaded;
      expect(state.order.currentStatus, RequestStatus.preparing);
      expect(state.actionFailure, isA<ValidationFailure>());
    });

    test('advanceTo the same status never reaches the repository', () async {
      final repository = _AdvanceCountingRepository();
      final cubit = ChosenOrderCubit(repository);
      addTearDown(cubit.close);
      await cubit.load('req-001');

      await cubit.advanceTo(RequestStatus.chosen);

      expect(repository.advanceCallCount, 0);
      final state = cubit.state as ChosenOrderLoaded;
      expect(state.order.currentStatus, RequestStatus.chosen);
      expect(state.actionFailure, isA<ValidationFailure>());
    });

    test('advanceStatus at delivered does not move the order', () async {
      final cubit = ChosenOrderCubit(MockPatientRequestRepository());
      addTearDown(cubit.close);
      await cubit.load('req-001');
      await cubit.advanceStatus();
      await cubit.advanceStatus();
      await cubit.advanceStatus();

      await cubit.advanceStatus();

      final state = cubit.state as ChosenOrderLoaded;
      expect(state.order.currentStatus, RequestStatus.delivered);
      expect(state.order.timeline, hasLength(4));
      expect(state.actionFailure, isA<ValidationFailure>());
    });

    test('sendMessage appends the pharmacist message', () async {
      final cubit = ChosenOrderCubit(
        MockPatientRequestRepository(
          clock: () => DateTime.utc(2026, 12, 14, 10, 30),
        ),
      );
      addTearDown(cubit.close);
      await cubit.load('req-001');

      expect(await cubit.sendMessage('تم تجهيز الطلب'), isTrue);

      final state = cubit.state as ChosenOrderLoaded;
      expect(state.messages, hasLength(4));
      expect(state.messages.last.sender, ChatSender.pharmacist);
      expect(state.messages.last.body, 'تم تجهيز الطلب');
      expect(state.actionFailure, isNull);
    });

    test('sendMessage stores the body trimmed', () async {
      final cubit = ChosenOrderCubit(MockPatientRequestRepository());
      addTearDown(cubit.close);
      await cubit.load('req-001');

      expect(await cubit.sendMessage('  تم تجهيز الطلب  '), isTrue);

      final state = cubit.state as ChosenOrderLoaded;
      expect(state.messages.last.body, 'تم تجهيز الطلب');
    });

    test('blank message is rejected without appending', () async {
      final cubit = ChosenOrderCubit(MockPatientRequestRepository());
      addTearDown(cubit.close);
      await cubit.load('req-001');

      expect(await cubit.sendMessage('   '), isFalse);

      final state = cubit.state as ChosenOrderLoaded;
      expect(state.messages, hasLength(3));
      expect(state.actionFailure, isA<ValidationFailure>());
    });

    test('load failure emits the error state with the request id', () async {
      final cubit = ChosenOrderCubit(
        MockPatientRequestRepository(simulateFailure: true),
      );
      addTearDown(cubit.close);

      await cubit.load('req-001');

      final state = cubit.state as ChosenOrderError;
      expect(state.failure, isA<UnexpectedFailure>());
      expect(state.requestId, 'req-001');
    });

    test('a second advance while one is running is ignored', () async {
      final repository = _GatedPatientRepository(
        MockPatientRequestRepository(),
      );
      final cubit = ChosenOrderCubit(repository);
      addTearDown(cubit.close);
      await cubit.load('req-001');

      final first = cubit.advanceStatus();
      final second = cubit.advanceStatus();
      repository.releaseAdvance();
      await Future.wait(<Future<void>>[first, second]);

      expect(repository.advanceCallCount, 1);
      final state = cubit.state as ChosenOrderLoaded;
      expect(state.order.currentStatus, RequestStatus.preparing);
      expect(state.order.timeline, hasLength(2));
    });

    test('a second chat send while one is running is ignored', () async {
      final repository = _GatedPatientRepository(
        MockPatientRequestRepository(),
      );
      final cubit = ChosenOrderCubit(repository);
      addTearDown(cubit.close);
      await cubit.load('req-001');

      final first = cubit.sendMessage('أهلا');
      final second = cubit.sendMessage('أهلا مرة أخرى');
      repository.releaseChat();
      await Future.wait(<Future<void>>[first, second]);

      expect(repository.chatCallCount, 1);
      expect((cubit.state as ChosenOrderLoaded).messages, hasLength(4));
    });
  });

  group('state equality', () {
    PatientRequest buildRequest() {
      return PatientRequest(
        id: 'req-test',
        createdAt: DateTime.utc(2026, 12, 14, 9, 30),
        responseDeadline: DateTime.utc(2026, 12, 14, 10, 42),
        area: 'مدينة نصر',
        distanceKm: 1.8,
        patientNotes: 'ملاحظة تجريبية',
        status: RequestStatus.newRequest,
      );
    }

    test('loaded list states with equal values compare equal', () {
      final first = PatientRequestListLoaded(
        requests: <PatientRequest>[buildRequest()],
        statusFilter: RequestStatus.newRequest,
        now: DateTime.utc(2026, 12, 14, 10),
      );
      final second = PatientRequestListLoaded(
        requests: <PatientRequest>[buildRequest()],
        statusFilter: RequestStatus.newRequest,
        now: DateTime.utc(2026, 12, 14, 10),
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('loaded list states with a different filter compare unequal', () {
      final first = PatientRequestListLoaded(
        requests: <PatientRequest>[buildRequest()],
        statusFilter: RequestStatus.newRequest,
        now: DateTime.utc(2026, 12, 14, 10),
      );
      final second = PatientRequestListLoaded(
        requests: <PatientRequest>[buildRequest()],
        statusFilter: RequestStatus.delivered,
        now: DateTime.utc(2026, 12, 14, 10),
      );

      expect(first, isNot(second));
    });

    test('editing states compare by entered values', () {
      expect(
        const SendOfferEditing(
          availability: Availability.full,
          priceText: '10',
          note: 'ملاحظة',
        ),
        const SendOfferEditing(
          availability: Availability.full,
          priceText: '10',
          note: 'ملاحظة',
        ),
      );
      expect(
        const SendOfferEditing(priceText: '10'),
        isNot(const SendOfferEditing(priceText: '11')),
      );
    });

    test('success states compare by offer value', () {
      expect(
        const SendOfferSuccess(
          PharmacistOffer(
            requestId: 'req-1',
            availability: Availability.partial,
          ),
        ),
        const SendOfferSuccess(
          PharmacistOffer(
            requestId: 'req-1',
            availability: Availability.partial,
          ),
        ),
      );
    });

    test('chosen loaded states compare by order and messages', () {
      ChosenOrder buildOrder() {
        return ChosenOrder(
          request: buildRequest().copyWith(status: RequestStatus.chosen),
          patientName: 'أحمد محمود',
          patientPhone: '01001234567',
          patientAddress: 'شارع الطيران',
          latitude: 30.0611,
          longitude: 31.3265,
          timeline: <OrderTimelineEntry>[
            OrderTimelineEntry(
              status: RequestStatus.chosen,
              at: DateTime.utc(2026, 12, 14, 10, 5),
            ),
          ],
        );
      }

      final message = ChatMessage(
        id: 'msg-1',
        sender: ChatSender.patient,
        body: 'أهلا',
        sentAt: DateTime.utc(2026, 12, 14, 10, 6),
      );
      final first = ChosenOrderLoaded(
        order: buildOrder(),
        messages: <ChatMessage>[message],
      );
      final second = ChosenOrderLoaded(
        order: buildOrder(),
        messages: <ChatMessage>[message],
      );

      expect(first, second);
    });
  });
}
