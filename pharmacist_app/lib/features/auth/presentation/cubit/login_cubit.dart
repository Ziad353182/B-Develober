import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/presentation/state/submission_state.dart';
import '../../data/datasources/login_fields.dart';
import '../../domain/usecases/sign_in_pharmacist.dart';
import 'login_state.dart';

/// Drives the pharmacist sign-in form.
///
/// It holds the form's values, decides when it may be submitted, and turns a
/// `ValidationFailure` into per-field messages. It holds **no rule about what
/// a valid account is** — that belongs to the backend, and the validators in
/// the core only save a round trip.
class LoginCubit extends Cubit<LoginState> {
  // The lint below asks for `this._signIn`; Dart does not allow it, because a
  // named parameter may not begin with an underscore.
  LoginCubit({
    required SignInPharmacist signIn,
    // ignore: prefer_initializing_formals
  }) : _signIn = signIn,
       super(const LoginState());

  final SignInPharmacist _signIn;

  void emailOrPhoneChanged(String value) => emit(
    state
        .copyWith(emailOrPhone: value)
        .copyWith(fieldErrors: _without(LoginFields.emailOrPhone)),
  );

  void passwordChanged(String value) => emit(
    state
        .copyWith(password: value)
        .copyWith(fieldErrors: _without(LoginFields.password)),
  );

  /// Sends the form.
  ///
  /// [isFormValid] is the `FormState`'s own verdict, passed in rather than
  /// recomputed: the validators live on the fields, and duplicating them here
  /// would be a second copy of every rule to keep in step.
  ///
  /// A second call while a request is in flight returns immediately. The
  /// button already detaches its callback while loading; this is the guard
  /// that holds when the call comes from the keyboard's "done" key instead.
  Future<void> submit({required bool isFormValid}) async {
    if (state.isSubmitting) {
      return;
    }

    emit(state.copyWith(hasAttemptedSubmit: true));

    if (!isFormValid) {
      return;
    }

    emit(
      state.copyWith(
        submission: const SubmissionState.inProgress(),
        fieldErrors: const <String, String>{},
      ),
    );

    final result = await _signIn(state.toCredentials());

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

  /// Returns the form to rest after the screen has reacted to the last result,
  /// so navigating back onto it does not navigate away again.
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
  static Map<String, String> _fieldErrorsFrom(Failure failure) =>
      switch (failure) {
        ValidationFailure(:final fieldErrors) => <String, String>{
          for (final entry in fieldErrors.entries)
            if (entry.value.isNotEmpty) entry.key: entry.value.first,
        },
        _ => const <String, String>{},
      };
}
