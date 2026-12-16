import 'package:material_ui/material_ui.dart' show immutable;

import '../../../../core/network/upload/upload_file.dart';
import '../../../../core/presentation/state/submission_state.dart';
import '../../domain/entities/pharmacy_registration.dart';
import '../../domain/entities/registration_outcome.dart';

/// Everything the registration screen is showing.
///
/// The form's values live here rather than in the widget so the rules that
/// read them — whether the form may be submitted, which field the backend
/// rejected — are testable without pumping a widget. The text fields keep
/// their own controllers for the caret and the keyboard; the value of record
/// is this one.
@immutable
class RegistrationState {
  const RegistrationState({
    this.pharmacyName = '',
    this.pharmacistName = '',
    this.phone = '',
    this.licenceNumber = '',
    this.password = '',
    this.licenceDocument,
    this.isPickingLicence = false,
    this.location,
    this.acceptedTerms = false,
    this.submission = const SubmissionState.idle(),
    this.fieldErrors = const <String, String>{},
    this.outcome,
    this.hasAttemptedSubmit = false,
  });

  final String pharmacyName;
  final String pharmacistName;
  final String phone;
  final String licenceNumber;
  final String password;

  final UploadFile? licenceDocument;

  /// The picker is open. The upload box shows its own progress rather than
  /// the whole form going busy.
  final bool isPickingLicence;

  final PharmacyLocation? location;
  final bool acceptedTerms;

  final SubmissionState submission;

  /// One message per field, from a `ValidationFailure`. The backend's
  /// wording, shown under the field it names; cleared as soon as that field
  /// is edited, because an error about a value the pharmacist has changed is
  /// an error about nothing.
  final Map<String, String> fieldErrors;

  /// Set once the submission came back. Decides which result screen is shown.
  final RegistrationOutcome? outcome;

  /// Whether submit has been pressed at least once. Until it has, the form
  /// stays quiet: marking a field red before anyone has finished typing in it
  /// is how a form reads as hostile.
  final bool hasAttemptedSubmit;

  bool get isSubmitting => submission.isInProgress;

  /// Whether the submit button is live.
  ///
  /// Only the terms gate it. Nothing else is checked here, because the design
  /// draws the button in its enabled state and the remaining rules are the
  /// validators' to report against the field that broke them.
  ///
  /// That the terms must be accepted at all is **an assumption**: no
  /// requirement states it. It is the ordinary meaning of the checkbox, and
  /// the disabled state it produces is one the design already defines.
  bool get canSubmit => acceptedTerms && !isSubmitting;

  /// The form as the domain sees it.
  PharmacyRegistration toRegistration() => PharmacyRegistration(
    pharmacyName: pharmacyName.trim(),
    pharmacistName: pharmacistName.trim(),
    phone: phone.trim(),
    licenceNumber: licenceNumber.trim(),
    password: password,
    acceptedTerms: acceptedTerms,
    licenceDocument: licenceDocument,
    location: location,
  );

  RegistrationState copyWith({
    String? pharmacyName,
    String? pharmacistName,
    String? phone,
    String? licenceNumber,
    String? password,
    UploadFile? licenceDocument,
    bool clearLicenceDocument = false,
    bool? isPickingLicence,
    PharmacyLocation? location,
    bool? acceptedTerms,
    SubmissionState? submission,
    Map<String, String>? fieldErrors,
    RegistrationOutcome? outcome,
    bool? hasAttemptedSubmit,
  }) => RegistrationState(
    pharmacyName: pharmacyName ?? this.pharmacyName,
    pharmacistName: pharmacistName ?? this.pharmacistName,
    phone: phone ?? this.phone,
    licenceNumber: licenceNumber ?? this.licenceNumber,
    password: password ?? this.password,
    licenceDocument: clearLicenceDocument
        ? null
        : licenceDocument ?? this.licenceDocument,
    isPickingLicence: isPickingLicence ?? this.isPickingLicence,
    location: location ?? this.location,
    acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    submission: submission ?? this.submission,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    outcome: outcome ?? this.outcome,
    hasAttemptedSubmit: hasAttemptedSubmit ?? this.hasAttemptedSubmit,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RegistrationState &&
          other.pharmacyName == pharmacyName &&
          other.pharmacistName == pharmacistName &&
          other.phone == phone &&
          other.licenceNumber == licenceNumber &&
          other.password == password &&
          identical(other.licenceDocument, licenceDocument) &&
          other.isPickingLicence == isPickingLicence &&
          identical(other.location, location) &&
          other.acceptedTerms == acceptedTerms &&
          other.submission == submission &&
          _sameErrors(other.fieldErrors, fieldErrors) &&
          identical(other.outcome, outcome) &&
          other.hasAttemptedSubmit == hasAttemptedSubmit;

  @override
  int get hashCode => Object.hash(
    pharmacyName,
    pharmacistName,
    phone,
    licenceNumber,
    password,
    licenceDocument,
    isPickingLicence,
    location,
    acceptedTerms,
    submission,
    Object.hashAllUnordered(
      fieldErrors.entries.map((e) => '${e.key}=${e.value}'),
    ),
    outcome,
    hasAttemptedSubmit,
  );

  static bool _sameErrors(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) {
      return false;
    }
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }
}
