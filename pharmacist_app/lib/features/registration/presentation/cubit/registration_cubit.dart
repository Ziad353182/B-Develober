import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/presentation/state/submission_state.dart';
import '../../data/datasources/registration_fields.dart';
import '../../domain/services/licence_document_picker.dart';
import '../../domain/usecases/submit_pharmacy_registration.dart';
import 'registration_state.dart';

/// Drives the pharmacy registration form.
///
/// It holds the form's values, decides when it may be submitted, and turns a
/// `ValidationFailure` into per-field messages. It holds **no rule about what
/// a valid licence number or a valid pharmacy is** — those belong to the
/// backend, and the validators in the core only save a round trip.
class RegistrationCubit extends Cubit<RegistrationState> {
  // The lint below asks for `this._submitRegistration`; Dart does not allow
  // it, because a named parameter may not begin with an underscore.
  RegistrationCubit({
    required SubmitPharmacyRegistration submitRegistration,
    required LicenceDocumentPicker licencePicker,
    // ignore: prefer_initializing_formals
  }) : _submitRegistration = submitRegistration,
       // ignore: prefer_initializing_formals
       _licencePicker = licencePicker,
       super(const RegistrationState());

  final SubmitPharmacyRegistration _submitRegistration;
  final LicenceDocumentPicker _licencePicker;

  void pharmacyNameChanged(String value) => emit(
    state
        .copyWith(pharmacyName: value)
        .copyWith(fieldErrors: _without(RegistrationFields.pharmacyName)),
  );

  void pharmacistNameChanged(String value) => emit(
    state
        .copyWith(pharmacistName: value)
        .copyWith(fieldErrors: _without(RegistrationFields.pharmacistName)),
  );

  void phoneChanged(String value) => emit(
    state
        .copyWith(phone: value)
        .copyWith(fieldErrors: _without(RegistrationFields.phone)),
  );

  void licenceNumberChanged(String value) => emit(
    state
        .copyWith(licenceNumber: value)
        .copyWith(fieldErrors: _without(RegistrationFields.licenceNumber)),
  );

  void passwordChanged(String value) => emit(
    state
        .copyWith(password: value)
        .copyWith(fieldErrors: _without(RegistrationFields.password)),
  );

  void termsToggled({required bool accepted}) =>
      emit(state.copyWith(acceptedTerms: accepted));

  /// Opens the picker and attaches whatever it returns.
  ///
  /// A second call while one is open is ignored: two pickers racing would
  /// leave whichever finished last attached, which is not necessarily the one
  /// the pharmacist chose.
  Future<void> pickLicenceDocument() async {
    if (state.isPickingLicence) {
      return;
    }
    emit(state.copyWith(isPickingLicence: true));

    final document = await _licencePicker.pick();

    if (isClosed) {
      return;
    }
    emit(
      state
          .copyWith(isPickingLicence: false, licenceDocument: document)
          .copyWith(fieldErrors: _without(RegistrationFields.licenceDocument)),
    );
  }

  void removeLicenceDocument() =>
      emit(state.copyWith(clearLicenceDocument: true));

  /// Sends the form.
  ///
  /// [isFormValid] is the `FormState`'s own verdict, passed in rather than
  /// recomputed: the validators live on the fields, and duplicating them here
  /// would be a second copy of every rule to keep in step.
  Future<void> submit({required bool isFormValid}) async {
    emit(state.copyWith(hasAttemptedSubmit: true));

    if (!state.canSubmit || !isFormValid) {
      return;
    }

    emit(
      state.copyWith(
        submission: const SubmissionState.inProgress(),
        fieldErrors: const <String, String>{},
      ),
    );

    final result = await _submitRegistration(state.toRegistration());

    if (isClosed) {
      return;
    }

    result.fold(
      onSuccess: (outcome) => emit(
        state.copyWith(
          submission: const SubmissionState.succeeded(),
          outcome: outcome,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          submission: SubmissionState.failed(failure),
          fieldErrors: _fieldErrorsFrom(failure),
        ),
      ),
    );
  }

  /// Returns the form to rest after the screen has reacted to the last
  /// result, so navigating back onto it does not navigate away again.
  void acknowledgeSubmission() =>
      emit(state.copyWith(submission: const SubmissionState.idle()));

  /// Clears the banner without clearing what the pharmacist typed.
  void dismissFailure() => acknowledgeSubmission();

  Map<String, String> _without(String field) {
    if (!state.fieldErrors.containsKey(field)) {
      return state.fieldErrors;
    }
    return Map<String, String>.of(state.fieldErrors)..remove(field);
  }

  /// The first message the backend sent for each field.
  ///
  /// First rather than all of them: a field that lists three problems is a
  /// field nobody reads, and the rest reappear on the next attempt.
  static Map<String, String> _fieldErrorsFrom(Failure failure) =>
      switch (failure) {
        ValidationFailure(:final fieldErrors) => <String, String>{
          for (final entry in fieldErrors.entries)
            if (entry.value.isNotEmpty) entry.key: entry.value.first,
        },
        _ => const <String, String>{},
      };
}
