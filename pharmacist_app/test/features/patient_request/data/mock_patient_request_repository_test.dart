import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/features/patient_request/data/mock_patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request.dart';

void main() {
  group('MockPatientRequestRepository fetchRequests', () {
    test('returns all seeded requests without a filter', () async {
      final repository = MockPatientRequestRepository();

      final result = await repository.fetchRequests();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, hasLength(4));
    });

    test(
      'new requests carry positive countdowns from the seeded now',
      () async {
        final repository = MockPatientRequestRepository();
        final now = MockPatientRequestRepository.seededNow;

        final result = await repository.fetchRequests(
          status: RequestStatus.newRequest,
        );
        final requests = result.valueOrNull ?? const <PatientRequest>[];

        expect(requests, hasLength(2));
        for (final request in requests) {
          expect(request.responseDeadline.isAfter(now), isTrue);
        }
      },
    );

    test(
      'filtering by a status with no seeded requests returns empty',
      () async {
        final repository = MockPatientRequestRepository();

        final result = await repository.fetchRequests(
          status: RequestStatus.preparing,
        );

        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull, isEmpty);
      },
    );

    test(
      'delivered and cancelled seeded cases are fetchable by filter',
      () async {
        final repository = MockPatientRequestRepository();

        final delivered = await repository.fetchRequests(
          status: RequestStatus.delivered,
        );
        final cancelled = await repository.fetchRequests(
          status: RequestStatus.cancelled,
        );

        expect(delivered.valueOrNull!.single.id, 'req-003');
        expect(cancelled.valueOrNull!.single.id, 'req-004');
      },
    );

    test('simulateFailure returns the unexpected failure', () async {
      final repository = MockPatientRequestRepository(simulateFailure: true);

      final result = await repository.fetchRequests();

      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });
  });

  group('MockPatientRequestRepository details and offers', () {
    test('fetchRequestDetails returns the seeded request', () async {
      final repository = MockPatientRequestRepository();

      final result = await repository.fetchRequestDetails('req-001');

      expect(result.valueOrNull?.area, 'مدينة نصر');
      expect(result.valueOrNull?.status, RequestStatus.newRequest);
    });

    test('fetchRequestDetails for an unknown id fails validation', () async {
      final repository = MockPatientRequestRepository();

      final result = await repository.fetchRequestDetails('req-404');

      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('sendOffer accepts a full offer with a positive price', () async {
      final repository = MockPatientRequestRepository();
      const offer = PharmacistOffer(
        requestId: 'req-002',
        availability: Availability.full,
        totalPrice: 180,
      );

      final result = await repository.sendOffer(offer);

      expect(result.valueOrNull, offer);
      expect(repository.sentOffers, contains(offer));
    });

    test(
      'sendOffer rejects a priced partial offer without storing it',
      () async {
        final repository = MockPatientRequestRepository();
        const offer = PharmacistOffer(
          requestId: 'req-002',
          availability: Availability.partial,
          totalPrice: 90,
        );

        final result = await repository.sendOffer(offer);

        expect(result.failureOrNull, isA<ValidationFailure>());
        expect(repository.sentOffers, isEmpty);
      },
    );
  });

  group('MockPatientRequestRepository chosen order and chat', () {
    test(
      'fetchChosenOrder returns the chosen order with its timeline',
      () async {
        final repository = MockPatientRequestRepository();

        final result = await repository.fetchChosenOrder('req-001');
        final order = result.valueOrNull!;

        expect(order.patientName, 'أحمد محمود');
        expect(order.currentStatus, RequestStatus.chosen);
        expect(order.timeline, hasLength(1));
      },
    );

    test('advanceOrderStatus appends the next step only', () async {
      final repository = MockPatientRequestRepository();

      final advanced = await repository.advanceOrderStatus(
        'req-001',
        RequestStatus.preparing,
      );

      expect(advanced.valueOrNull?.currentStatus, RequestStatus.preparing);
      expect(advanced.valueOrNull?.timeline, hasLength(2));
    });

    test('advanceOrderStatus rejects skipping a step', () async {
      final repository = MockPatientRequestRepository();

      final result = await repository.advanceOrderStatus(
        'req-001',
        RequestStatus.readyForPickup,
      );

      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('chat seed contains both directions in order', () async {
      final repository = MockPatientRequestRepository();

      final result = await repository.fetchChatMessages('req-001');
      final messages = result.valueOrNull!;

      expect(messages, hasLength(3));
      expect(messages.first.sender, ChatSender.patient);
      expect(messages[1].sender, ChatSender.pharmacist);
      expect(messages.last.sender, ChatSender.patient);
    });

    test(
      'sendChatMessage appends a pharmacist message with clock time',
      () async {
        final fixedNow = DateTime.utc(2026, 12, 14, 10, 30);
        final repository = MockPatientRequestRepository(clock: () => fixedNow);

        final sent = await repository.sendChatMessage('req-001', 'تم التجهيز');
        final all = await repository.fetchChatMessages('req-001');

        expect(sent.valueOrNull?.sender, ChatSender.pharmacist);
        expect(sent.valueOrNull?.sentAt, fixedNow);
        expect(all.valueOrNull, hasLength(4));
        expect(all.valueOrNull!.last.body, 'تم التجهيز');
      },
    );

    test('sendChatMessage rejects a blank body', () async {
      final repository = MockPatientRequestRepository();

      final result = await repository.sendChatMessage('req-001', '   ');

      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });
}
