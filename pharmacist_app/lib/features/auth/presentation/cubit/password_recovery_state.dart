import 'package:material_ui/material_ui.dart' show immutable;

import '../../../../core/presentation/state/submission_state.dart';

/// Everything the password-recovery screen is showing.
///
/// Same arrangement as `LoginState`: the value of record lives here, the text
/// field keeps its controller for the caret and the keyboard.
///
/// It holds no step counter and no "code sent" flag, because **there is no
/// second step to model yet** — what recovery does after the request is a
/// backend decision that has not been made.
@immutable
class PasswordRecoveryState {
  const PasswordRecoveryState({
    this.phone = '',
    this.submission = const SubmissionState.idle(),
    this.fieldErrors = const <String, String>{},
    this.hasAttemptedSubmit = false,
    this.isRequestAccepted = false,
  });

  final String phone;
  final SubmissionState submission;

  /// One message per field, from a `ValidationFailure`, cleared when that
  /// field is edited.
  final Map<String, String> fieldErrors;

  /// Whether send has been pressed at least once. Until it has, the form stays
  /// quiet.
  final bool hasAttemptedSubmit;

  /// Set once the platform accepted the request. The screen swaps the form for
  /// its confirmation and does not send again.
  final bool isRequestAccepted;

  bool get isSubmitting => submission.isInProgress;

  bool get canSubmit => !isSubmitting;

  /// The number as the domain takes it.
  String get trimmedPhone => phone.trim();

  PasswordRecoveryState copyWith({
    String? phone,
    SubmissionState? submission,
    Map<String, String>? fieldErrors,
    bool? hasAttemptedSubmit,
    bool? isRequestAccepted,
  }) => PasswordRecoveryState(
    phone: phone ?? this.phone,
    submission: submission ?? this.submission,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    hasAttemptedSubmit: hasAttemptedSubmit ?? this.hasAttemptedSubmit,
    isRequestAccepted: isRequestAccepted ?? this.isRequestAccepted,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PasswordRecoveryState &&
          other.phone == phone &&
          other.submission == submission &&
          other.hasAttemptedSubmit == hasAttemptedSubmit &&
          other.isRequestAccepted == isRequestAccepted &&
          _sameErrors(other.fieldErrors, fieldErrors);

  @override
  int get hashCode => Object.hash(
    phone,
    submission,
    hasAttemptedSubmit,
    isRequestAccepted,
    Object.hashAllUnordered(
      fieldErrors.entries.map((e) => '${e.key}:${e.value}'),
    ),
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
