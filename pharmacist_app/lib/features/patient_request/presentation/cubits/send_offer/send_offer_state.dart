import 'package:equatable/equatable.dart';

import '../../../../../core/error/failure.dart';
import '../../../domain/patient_request.dart';
import '../../../domain/patient_request_rules.dart';

/// Send-offer states. Editing and failure states both carry the entered
/// availability, price text and note so a retry never loses user input.
sealed class SendOfferState extends Equatable {
  const SendOfferState();

  @override
  List<Object?> get props => const <Object?>[];
}

/// While the request details load. The page shows the form only once the
/// cubit holds the request, so submit stays disabled until then.
final class SendOfferLoadingDetails extends SendOfferState {
  const SendOfferLoadingDetails(this.requestId);

  final String requestId;

  @override
  List<Object?> get props => <Object?>[requestId];
}

/// The details fetch failed before the form could render.
final class SendOfferLoadError extends SendOfferState {
  const SendOfferLoadError({required this.failure, required this.requestId});

  final Failure failure;
  final String requestId;

  @override
  List<Object?> get props => <Object?>[failure, requestId];
}

final class SendOfferEditing extends SendOfferState {
  const SendOfferEditing({
    this.availability,
    this.priceText = '',
    this.note = '',
  });

  final Availability? availability;
  final String priceText;
  final String note;

  @override
  List<Object?> get props => <Object?>[availability, priceText, note];
}

final class SendOfferSubmitting extends SendOfferState {
  const SendOfferSubmitting({
    required this.availability,
    required this.priceText,
    required this.note,
  });

  final Availability availability;
  final String priceText;
  final String note;

  @override
  List<Object?> get props => <Object?>[availability, priceText, note];
}

final class SendOfferSuccess extends SendOfferState {
  const SendOfferSuccess(this.offer);

  final PharmacistOffer offer;

  @override
  List<Object?> get props => <Object?>[offer];
}

final class SendOfferFailure extends SendOfferState {
  const SendOfferFailure({
    required this.availability,
    required this.priceText,
    required this.note,
    this.violation,
    this.failure,
  });

  final Availability? availability;
  final String priceText;
  final String note;
  final OfferPriceViolation? violation;
  final Failure? failure;

  @override
  List<Object?> get props => <Object?>[
    availability,
    priceText,
    note,
    violation,
    failure,
  ];
}
