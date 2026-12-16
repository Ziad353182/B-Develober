import 'package:material_ui/material_ui.dart' show immutable;

import '../../../../core/presentation/state/submission_state.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/pharmacist_credentials.dart';

/// Everything the sign-in screen is showing.
///
/// The form's values live here rather than in the widget so the rules that
/// read them are testable without pumping a widget. The text fields keep their
/// own controllers for the caret and the keyboard; the value of record is this
/// one. The same arrangement as `RegistrationState`, deliberately.
@immutable
class LoginState {
  const LoginState({
    this.emailOrPhone = '',
    this.password = '',
    this.submission = const SubmissionState.idle(),
    this.fieldErrors = const <String, String>{},
    this.outcome,
    this.hasAttemptedSubmit = false,
  });

  final String emailOrPhone;
  final String password;

  final SubmissionState submission;

  /// One message per field, from a `ValidationFailure`. The backend's wording,
  /// shown under the field it names; cleared as soon as that field is edited,
  /// because an error about a value the pharmacist has changed is an error
  /// about nothing.
  final Map<String, String> fieldErrors;

  /// Set once the request came back with an account. Decides where the screen
  /// sends the pharmacist next.
  final AuthSession? outcome;

  /// Whether sign in has been pressed at least once. Until it has, the form
  /// stays quiet: marking a field red before anyone has finished typing in it
  /// is how a form reads as hostile.
  final bool hasAttemptedSubmit;

  bool get isSubmitting => submission.isInProgress;

  /// Whether the sign-in button is live.
  ///
  /// Only the request in flight disables it. Nothing else is checked here,
  /// because the design draws the button in its enabled state and the
  /// remaining rules are the validators' to report against the field that
  /// broke them — the same decision the registration form makes.
  bool get canSubmit => !isSubmitting;

  /// The form as the domain sees it.
  PharmacistCredentials toCredentials() => PharmacistCredentials(
    emailOrPhone: emailOrPhone.trim(),
    password: password,
  );

  LoginState copyWith({
    String? emailOrPhone,
    String? password,
    SubmissionState? submission,
    Map<String, String>? fieldErrors,
    AuthSession? outcome,
    bool? hasAttemptedSubmit,
  }) => LoginState(
    emailOrPhone: emailOrPhone ?? this.emailOrPhone,
    password: password ?? this.password,
    submission: submission ?? this.submission,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    outcome: outcome ?? this.outcome,
    hasAttemptedSubmit: hasAttemptedSubmit ?? this.hasAttemptedSubmit,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoginState &&
          other.emailOrPhone == emailOrPhone &&
          other.password == password &&
          other.submission == submission &&
          _sameErrors(other.fieldErrors, fieldErrors) &&
          identical(other.outcome, outcome) &&
          other.hasAttemptedSubmit == hasAttemptedSubmit;

  @override
  int get hashCode => Object.hash(
    emailOrPhone,
    password,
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
