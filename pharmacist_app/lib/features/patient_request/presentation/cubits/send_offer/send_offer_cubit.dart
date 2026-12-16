import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/logging/app_logger.dart';
import '../../../domain/patient_request.dart';
import '../../../domain/patient_request_repository.dart';
import '../../../domain/patient_request_rules.dart';
import 'send_offer_state.dart';

export 'send_offer_state.dart';

class SendOfferCubit extends Cubit<SendOfferState> {
  SendOfferCubit(this._repository, {required this.requestId, this._logger})
    : super(const SendOfferEditing());

  final PatientRequestRepository _repository;
  final String requestId;
  final AppLogger? _logger;

  /// The request under review, set by [load]. Page input data, not form
  /// state, so it lives outside the sealed states the form swaps between.
  PatientRequest? request;
  int _loadSequence = 0;

  Future<void> load() async {
    // A slower earlier load must not overwrite a newer one's result.
    final sequence = ++_loadSequence;
    emit(SendOfferLoadingDetails(requestId));
    final result = await _repository.fetchRequestDetails(requestId);
    if (isClosed || sequence != _loadSequence) {
      return;
    }
    result.fold(
      onSuccess: (loaded) {
        request = loaded;
        emit(const SendOfferEditing());
      },
      onFailure: (failure) {
        _logger?.warning(
          'request details load failed (request: $requestId)',
          error: failure,
        );
        emit(SendOfferLoadError(failure: failure, requestId: requestId));
      },
    );
  }

  ({Availability? availability, String priceText, String note}) _currentData() {
    return switch (state) {
      SendOfferEditing(:final availability, :final priceText, :final note) => (
        availability: availability,
        priceText: priceText,
        note: note,
      ),
      SendOfferSubmitting(:final availability, :final priceText, :final note) =>
        (availability: availability, priceText: priceText, note: note),
      SendOfferFailure(:final availability, :final priceText, :final note) => (
        availability: availability,
        priceText: priceText,
        note: note,
      ),
      SendOfferSuccess(:final offer) => (
        availability: offer.availability,
        priceText: offer.totalPrice?.toString() ?? '',
        note: offer.note ?? '',
      ),
      SendOfferLoadingDetails() ||
      SendOfferLoadError() => (availability: null, priceText: '', note: ''),
    };
  }

  void _emitEditing({
    Availability? availability,
    String? priceText,
    String? note,
  }) {
    // Editing during a send would leave the submitting state and defeat
    // the duplicate guard in submit, so the form is frozen while sending.
    if (state is SendOfferSubmitting) {
      return;
    }
    final data = _currentData();
    emit(
      SendOfferEditing(
        availability: availability ?? data.availability,
        priceText: priceText ?? data.priceText,
        note: note ?? data.note,
      ),
    );
  }

  void selectAvailability(Availability availability) {
    _emitEditing(availability: availability);
  }

  void setPriceText(String priceText) {
    _emitEditing(priceText: priceText);
  }

  void setNote(String note) {
    _emitEditing(note: note);
  }

  Future<void> submit() async {
    // A second tap while a send is running would record a duplicate offer;
    // the button loading state only hides the tap, this refuses it.
    if (state is SendOfferSubmitting) {
      return;
    }
    final data = _currentData();
    final availability = data.availability;
    if (availability == null) {
      emit(
        SendOfferFailure(
          availability: null,
          priceText: data.priceText,
          note: data.note,
          failure: const Failure.validation(
            fieldErrors: <String, List<String>>{
              'availability': <String>['required'],
            },
          ),
        ),
      );
      return;
    }

    final trimmedPrice = data.priceText.trim();
    double? totalPrice;
    if (trimmedPrice.isNotEmpty) {
      totalPrice = double.tryParse(trimmedPrice);
      if (totalPrice == null) {
        emit(
          SendOfferFailure(
            availability: availability,
            priceText: data.priceText,
            note: data.note,
            failure: const Failure.validation(
              fieldErrors: <String, List<String>>{
                'totalPrice': <String>['invalid_number'],
              },
            ),
          ),
        );
        return;
      }
    }

    final violation = OfferPricingRule.violationFor(
      availability: availability,
      totalPrice: totalPrice,
    );
    if (violation != null) {
      emit(
        SendOfferFailure(
          availability: availability,
          priceText: data.priceText,
          note: data.note,
          violation: violation,
        ),
      );
      return;
    }

    emit(
      SendOfferSubmitting(
        availability: availability,
        priceText: data.priceText,
        note: data.note,
      ),
    );
    final offer = PharmacistOffer(
      requestId: requestId,
      availability: availability,
      totalPrice: totalPrice,
      note: data.note.trim().isEmpty ? null : data.note.trim(),
    );
    final result = await _repository.sendOffer(offer);
    if (isClosed) {
      return;
    }
    result.fold(
      onSuccess: (sentOffer) {
        _logger?.info('offer sent (request: $requestId)');
        emit(SendOfferSuccess(sentOffer));
      },
      onFailure: (failure) {
        _logger?.warning(
          'offer send failed (request: $requestId)',
          error: failure,
        );
        emit(
          SendOfferFailure(
            availability: availability,
            priceText: data.priceText,
            note: data.note,
            failure: failure,
          ),
        );
      },
    );
  }

  Future<void> retry() {
    return submit();
  }
}
