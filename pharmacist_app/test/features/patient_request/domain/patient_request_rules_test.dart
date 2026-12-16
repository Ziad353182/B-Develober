import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request_rules.dart';

PatientRequest buildRequest({
  RequestStatus status = RequestStatus.newRequest,
  DateTime? deadline,
}) {
  return PatientRequest(
    id: 'req-test',
    createdAt: DateTime.utc(2026, 12, 14, 9, 30),
    responseDeadline: deadline ?? DateTime.utc(2026, 12, 14, 10, 42),
    area: 'مدينة نصر',
    distanceKm: 1.8,
    patientNotes: 'ملاحظة تجريبية',
    status: status,
  );
}

ChosenOrder buildOrder(List<OrderTimelineEntry> timeline) {
  return ChosenOrder(
    request: buildRequest(status: RequestStatus.chosen),
    patientName: 'أحمد محمود',
    patientPhone: '01001234567',
    patientAddress: 'شارع الطيران، مدينة نصر',
    latitude: 30.0611,
    longitude: 31.3265,
    timeline: timeline,
  );
}

void main() {
  group('OfferPricingRule', () {
    test('full availability accepts a positive total price', () {
      const offer = PharmacistOffer(
        requestId: 'req-test',
        availability: Availability.full,
        totalPrice: 250,
        note: 'متوفر كاملا',
      );

      expect(OfferPricingRule.violationForOffer(offer), isNull);
      expect(OfferPricingRule.isTotalPriceRequired(Availability.full), isTrue);
    });

    test('full availability without a total price is rejected', () {
      const offer = PharmacistOffer(
        requestId: 'req-test',
        availability: Availability.full,
      );

      expect(
        OfferPricingRule.violationForOffer(offer),
        OfferPriceViolation.missingTotalPrice,
      );
    });

    test('full availability with a zero price is rejected', () {
      const offer = PharmacistOffer(
        requestId: 'req-test',
        availability: Availability.full,
        totalPrice: 0,
      );

      expect(
        OfferPricingRule.violationForOffer(offer),
        OfferPriceViolation.nonPositiveTotalPrice,
      );
    });

    test('full availability with a NaN price is rejected', () {
      const offer = PharmacistOffer(
        requestId: 'req-test',
        availability: Availability.full,
        totalPrice: double.nan,
      );

      expect(
        OfferPricingRule.violationForOffer(offer),
        OfferPriceViolation.nonPositiveTotalPrice,
      );
    });

    test('full availability with infinite prices is rejected', () {
      for (final price in <double>[double.infinity, double.negativeInfinity]) {
        final offer = PharmacistOffer(
          requestId: 'req-test',
          availability: Availability.full,
          totalPrice: price,
        );

        expect(
          OfferPricingRule.violationForOffer(offer),
          OfferPriceViolation.nonPositiveTotalPrice,
          reason: 'price: $price',
        );
      }
    });

    test('partial availability carries no total price', () {
      const offer = PharmacistOffer(
        requestId: 'req-test',
        availability: Availability.partial,
        note: 'متوفر جزء من الأصناف',
      );

      expect(OfferPricingRule.violationForOffer(offer), isNull);
      expect(
        OfferPricingRule.isTotalPriceRequired(Availability.partial),
        isFalse,
      );
    });

    test('partial availability with a total price is rejected', () {
      const offer = PharmacistOffer(
        requestId: 'req-test',
        availability: Availability.partial,
        totalPrice: 100,
      );

      expect(
        OfferPricingRule.violationForOffer(offer),
        OfferPriceViolation.unexpectedTotalPrice,
      );
    });

    test('unavailable carries no total price and rejects one', () {
      const withoutPrice = PharmacistOffer(
        requestId: 'req-test',
        availability: Availability.unavailable,
        note: 'غير متوفر اليوم',
      );
      const withPrice = PharmacistOffer(
        requestId: 'req-test',
        availability: Availability.unavailable,
        totalPrice: 100,
      );

      expect(OfferPricingRule.violationForOffer(withoutPrice), isNull);
      expect(
        OfferPricingRule.violationForOffer(withPrice),
        OfferPriceViolation.unexpectedTotalPrice,
      );
    });
  });

  group('PatientContactRule', () {
    test('contact stays hidden before the patient chooses a pharmacy', () {
      final order = buildOrder(<OrderTimelineEntry>[
        OrderTimelineEntry(
          status: RequestStatus.preparing,
          at: DateTime.utc(2026, 12, 14, 10, 5),
        ),
      ]);

      expect(PatientContactRule.canRevealContact(order), isFalse);
    });

    test('contact is revealed after the chosen timeline entry', () {
      final order = buildOrder(<OrderTimelineEntry>[
        OrderTimelineEntry(
          status: RequestStatus.chosen,
          at: DateTime.utc(2026, 12, 14, 9, 57),
        ),
        OrderTimelineEntry(
          status: RequestStatus.preparing,
          at: DateTime.utc(2026, 12, 14, 10, 5),
        ),
      ]);

      expect(PatientContactRule.canRevealContact(order), isTrue);
    });

    test('contact stays hidden with an empty timeline', () {
      expect(
        PatientContactRule.canRevealContact(buildOrder(const [])),
        isFalse,
      );
    });
  });

  group('ResponseCountdown', () {
    final now = DateTime.utc(2026, 12, 14, 10);

    test('remaining time is the deadline minus the injected now', () {
      final request = buildRequest(
        deadline: now.add(const Duration(minutes: 42)),
      );

      expect(
        ResponseCountdown.remainingForRequest(request, now),
        const Duration(minutes: 42),
      );
      expect(ResponseCountdown.hasExpired(request, now), isFalse);
    });

    test('remaining time goes negative after the deadline', () {
      final request = buildRequest(
        deadline: now.add(const Duration(minutes: 5)),
      );
      final later = now.add(const Duration(minutes: 20));

      expect(
        ResponseCountdown.remainingForRequest(request, later),
        const Duration(minutes: -15),
      );
      expect(ResponseCountdown.hasExpired(request, later), isTrue);
    });

    test('the deadline instant itself counts as expired', () {
      final request = buildRequest(deadline: now);

      expect(
        ResponseCountdown.remainingForRequest(request, now),
        Duration.zero,
      );
      expect(ResponseCountdown.hasExpired(request, now), isTrue);
    });
  });

  group('RequestDistanceRule', () {
    test('a positive distance passes through unchanged', () {
      expect(RequestDistanceRule.safeKm(2.75), 2.75);
      expect(RequestDistanceRule.safeKm(0), 0);
    });

    test('negative and non-finite distances read as zero', () {
      expect(RequestDistanceRule.safeKm(-1.5), 0);
      expect(RequestDistanceRule.safeKm(double.nan), 0);
      expect(RequestDistanceRule.safeKm(double.infinity), 0);
      expect(RequestDistanceRule.safeKm(double.negativeInfinity), 0);
    });
  });

  group('OrderProgressionRule', () {
    test('advances in order chosen, preparing, readyForPickup, delivered', () {
      expect(
        OrderProgressionRule.nextStatus(RequestStatus.chosen),
        RequestStatus.preparing,
      );
      expect(
        OrderProgressionRule.nextStatus(RequestStatus.preparing),
        RequestStatus.readyForPickup,
      );
      expect(
        OrderProgressionRule.nextStatus(RequestStatus.readyForPickup),
        RequestStatus.delivered,
      );
    });

    test('delivered has no next status', () {
      expect(OrderProgressionRule.nextStatus(RequestStatus.delivered), isNull);
      expect(OrderProgressionRule.nextStatus(RequestStatus.newRequest), isNull);
      expect(OrderProgressionRule.nextStatus(RequestStatus.cancelled), isNull);
    });

    test('skipping or reversing a step is not allowed', () {
      expect(
        OrderProgressionRule.canAdvanceTo(
          from: RequestStatus.chosen,
          to: RequestStatus.readyForPickup,
        ),
        isFalse,
      );
      expect(
        OrderProgressionRule.canAdvanceTo(
          from: RequestStatus.preparing,
          to: RequestStatus.chosen,
        ),
        isFalse,
      );
      expect(
        OrderProgressionRule.canAdvanceTo(
          from: RequestStatus.chosen,
          to: RequestStatus.preparing,
        ),
        isTrue,
      );
    });
  });
}
