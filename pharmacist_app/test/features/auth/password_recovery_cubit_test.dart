import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/auth/data/datasources/login_fields.dart';
import 'package:pharmacist_app/features/auth/domain/entities/auth_session.dart';
import 'package:pharmacist_app/features/auth/domain/entities/pharmacist_credentials.dart';
import 'package:pharmacist_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:pharmacist_app/features/auth/domain/usecases/request_password_reset.dart';
import 'package:pharmacist_app/features/auth/presentation/cubit/password_recovery_cubit.dart';

class _FakeRepository implements AuthRepository {
  _FakeRepository(this.answer);

  Result<void> Function(int attempt) answer;
  int calls = 0;
  String? lastPhone;

  @override
  Future<Result<void>> requestPasswordReset(String phone) async {
    lastPhone = phone;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return answer(calls++);
  }

  @override
  Future<Result<AuthSession>> signIn(PharmacistCredentials credentials) async =>
      throw UnimplementedError('not exercised by these tests');
}

void main() {
  late _FakeRepository repository;
  late PasswordRecoveryCubit cubit;

  PasswordRecoveryCubit build(Result<void> Function(int) answer) {
    repository = _FakeRepository(answer);
    return PasswordRecoveryCubit(request: RequestPasswordReset(repository));
  }

  tearDown(() => cubit.close());

  test('starts idle, with nothing typed and nothing accepted', () {
    cubit = build((_) => const Success<void>(null));

    expect(cubit.state.phone, isEmpty);
    expect(cubit.state.isSubmitting, isFalse);
    expect(cubit.state.isRequestAccepted, isFalse);
    expect(cubit.state.hasAttemptedSubmit, isFalse);
  });

  test('an invalid form sends nothing but does mark the attempt', () async {
    cubit = build((_) => const Success<void>(null));

    await cubit.submit(isFormValid: false);

    expect(repository.calls, 0);
    expect(cubit.state.hasAttemptedSubmit, isTrue);
  });

  test('the number reaches the repository trimmed', () async {
    cubit = build((_) => const Success<void>(null))
      ..phoneChanged('  01012345678  ');

    await cubit.submit(isFormValid: true);

    expect(repository.lastPhone, '01012345678');
  });

  test('a second submit while one is in flight sends once', () async {
    cubit = build((_) => const Success<void>(null))
      ..phoneChanged('01012345678');

    final first = cubit.submit(isFormValid: true);
    final second = cubit.submit(isFormValid: true);
    await Future.wait(<Future<void>>[first, second]);

    expect(repository.calls, 1);
  });

  test('an accepted request is not sent again', () async {
    cubit = build((_) => const Success<void>(null))
      ..phoneChanged('01012345678');

    await cubit.submit(isFormValid: true);
    await cubit.submit(isFormValid: true);

    expect(repository.calls, 1);
    expect(cubit.state.isRequestAccepted, isTrue);
  });

  test('a validation failure becomes a message under the field', () async {
    cubit = build(
      (_) => const FailureResult<void>(
        ValidationFailure(
          fieldErrors: <String, List<String>>{
            LoginFields.emailOrPhone: <String>['first', 'second'],
          },
        ),
      ),
    )..phoneChanged('01012340000');

    await cubit.submit(isFormValid: true);

    expect(cubit.state.fieldErrors[LoginFields.emailOrPhone], 'first');
    expect(cubit.state.isRequestAccepted, isFalse);
  });

  test('editing the number clears the error the backend set', () async {
    cubit = build(
      (_) => const FailureResult<void>(
        ValidationFailure(
          fieldErrors: <String, List<String>>{
            LoginFields.emailOrPhone: <String>['no such account'],
          },
        ),
      ),
    )..phoneChanged('01012340000');

    await cubit.submit(isFormValid: true);
    expect(cubit.state.fieldErrors, isNotEmpty);

    cubit.phoneChanged('01012340001');
    expect(cubit.state.fieldErrors, isEmpty);
  });

  test('a 503 is retryable and the retry is accepted', () async {
    cubit = build(
      (attempt) => attempt == 0
          ? const FailureResult<void>(ServerFailure(statusCode: 503))
          : const Success<void>(null),
    )..phoneChanged('01012349999');

    await cubit.submit(isFormValid: true);
    expect(cubit.state.submission.isFailed, isTrue);
    expect(cubit.state.submission.failureOrNull!.isRetryable, isTrue);

    await cubit.submit(isFormValid: true);
    expect(cubit.state.isRequestAccepted, isTrue);
  });

  test('dismissing the banner keeps what was typed', () async {
    cubit = build((_) => const FailureResult<void>(NetworkFailure()))
      ..phoneChanged('01012347777');

    await cubit.submit(isFormValid: true);
    cubit.dismissFailure();

    expect(cubit.state.submission.isFailed, isFalse);
    expect(cubit.state.submission.isInProgress, isFalse);
    expect(cubit.state.phone, '01012347777');
  });
}
