import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/presentation/state/submission_state.dart';
import '../../data/datasources/login_fields.dart';
import '../../domain/usecases/request_password_reset.dart';
import 'password_recovery_state.dart';

/// Drives the password-recovery request.
///
/// The same shape as `LoginCubit`, for the same reasons: one in-flight guard,
/// backend field errors cleared on edit, and no rule of its own about what a
/// recoverable account is.
class PasswordRecoveryCubit extends Cubit<PasswordRecoveryState> {
  // The lint below asks for `this._request`; Dart does not allow a named
  // parameter to begin with an underscore.
  PasswordRecoveryCubit({
    required RequestPasswordReset request,
    // ignore: prefer_initializing_formals
  }) : _request = request,
       super(const PasswordRecoveryState());

  final RequestPasswordReset _request;

  void phoneChanged(String value) => emit(
    state
        .copyWith(phone: value)
        .copyWith(fieldErrors: _without(LoginFields.emailOrPhone)),
  );

  /// Sends the request.
  ///
  /// A second call while one is in flight returns immediately — the guard that
  /// holds when the call comes from the keyboard's "done" key rather than from
  /// the button, which detaches its own callback while loading.
  Future<void> submit({required bool isFormValid}) async {
    if (state.isSubmitting || state.isRequestAccepted) {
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

    final result = await _request(state.trimmedPhone);

    if (isClosed) {
      return;
    }

    result.fold(
      onSuccess: (_) => emit(
        state.copyWith(
          submission: const SubmissionState.succeeded(),
          isRequestAccepted: true,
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

  /// Clears the banner without clearing what was typed.
  void dismissFailure() =>
      emit(state.copyWith(submission: const SubmissionState.idle()));

  Map<String, String> _without(String field) {
    if (!state.fieldErrors.containsKey(field)) {
      return state.fieldErrors;
    }
    return Map<String, String>.of(state.fieldErrors)..remove(field);
  }

  static Map<String, String> _fieldErrorsFrom(Failure failure) =>
      switch (failure) {
        ValidationFailure(:final fieldErrors) => <String, String>{
          for (final entry in fieldErrors.entries)
            if (entry.value.isNotEmpty) entry.key: entry.value.first,
        },
        _ => const <String, String>{},
      };
}
