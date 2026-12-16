import 'patient_request.dart';

/// Why an offer cannot be submitted yet.
enum OfferPriceViolation {
  missingTotalPrice,
  unexpectedTotalPrice,
  nonPositiveTotalPrice,
}

/// Pricing rule for offers, kept in this one place so it can flip once the
/// designer and senior decision lands. Pending confirmation: a total price is
/// required and shown only for full availability; partial and unavailable
/// offers carry no total price.
abstract final class OfferPricingRule {
  static bool isTotalPriceRequired(Availability availability) =>
      availability == Availability.full;

  static OfferPriceViolation? violationFor({
    required Availability availability,
    required double? totalPrice,
  }) {
    if (isTotalPriceRequired(availability)) {
      if (totalPrice == null) {
        return OfferPriceViolation.missingTotalPrice;
      }
      if (!totalPrice.isFinite || totalPrice <= 0) {
        return OfferPriceViolation.nonPositiveTotalPrice;
      }
      return null;
    }
    if (totalPrice != null) {
      return OfferPriceViolation.unexpectedTotalPrice;
    }
    return null;
  }

  static OfferPriceViolation? violationForOffer(PharmacistOffer offer) {
    return violationFor(
      availability: offer.availability,
      totalPrice: offer.totalPrice,
    );
  }
}

/// Patient contact details may be revealed only after a chosen entry exists
/// in the order timeline.
abstract final class PatientContactRule {
  static bool canRevealContact(ChosenOrder order) {
    return order.timeline.any((entry) => entry.status == RequestStatus.chosen);
  }
}

/// Countdown arithmetic against an injected clock value.
abstract final class ResponseCountdown {
  static Duration remaining({
    required DateTime deadline,
    required DateTime now,
  }) {
    return deadline.difference(now);
  }

  static Duration remainingForRequest(PatientRequest request, DateTime now) {
    return remaining(deadline: request.responseDeadline, now: now);
  }

  static bool hasExpired(PatientRequest request, DateTime now) {
    return remainingForRequest(request, now) <= Duration.zero;
  }
}

/// Distance values a label may show: negative and non-finite distances
/// read as zero instead of broken formatting.
abstract final class RequestDistanceRule {
  static double safeKm(double distanceKm) {
    return distanceKm.isFinite && distanceKm > 0 ? distanceKm : 0.0;
  }
}

/// Order progression after the patient choice: chosen, then preparing, then
/// readyForPickup, then delivered. Steps cannot be skipped or reversed.
abstract final class OrderProgressionRule {
  static const List<RequestStatus> progression = <RequestStatus>[
    RequestStatus.chosen,
    RequestStatus.preparing,
    RequestStatus.readyForPickup,
    RequestStatus.delivered,
  ];

  static RequestStatus? nextStatus(RequestStatus current) {
    final index = progression.indexOf(current);
    if (index < 0 || index >= progression.length - 1) {
      return null;
    }
    return progression[index + 1];
  }

  static bool canAdvanceTo({
    required RequestStatus from,
    required RequestStatus to,
  }) {
    return nextStatus(from) == to;
  }
}
