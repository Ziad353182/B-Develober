import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/result/result.dart';
import 'package:pharmacist_app/features/auth/data/datasources/login_fields.dart';
import 'package:pharmacist_app/features/auth/domain/entities/login_outcome.dart';
import 'package:pharmacist_app/features/auth/domain/entities/pharmacist_credentials.dart';
import 'package:pharmacist_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:pharmacist_app/features/auth/domain/usecases/sign_in_pharmacist.dart';
import 'package:pharmacist_app/features/auth/presentation/cubit/login_cubit.dart';

class _FakeRepository implements AuthRepository {
  _FakeRepository(this.answer);

  Result<LoginOutcome> Function(int attempt) answer;
  int calls = 0;
  PharmacistCredentials? lastCredentials;

  @override
  Future<Result<LoginOutcome>> signIn(PharmacistCredentials credentials) async {
    lastCredentials = credentials;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return answer(calls++);
  }
}

const _active = LoginOutcome(status: PharmacistAccountStatus.active);

void main() {
  late _FakeRepository repository;
  late LoginCubit cubit;

  setUp(() {
    repository = _FakeRepository((_) => const Success(_active));
    cubit = LoginCubit(signIn: SignInPharmacist(repository));
  });

  tearDown(() => cubit.close());

  test('starts idle, empty and quiet', () {
    expect(cubit.state.phone, isEmpty);
    expect(cubit.state.password, isEmpty);
    expect(cubit.state.hasAttemptedSubmit, isFalse);
    expect(cubit.state.canSubmit, isTrue);
  });

  test('an invalid form marks the attempt and sends nothing', () async {
    await cubit.submit(isFormValid: false);

    expect(cubit.state.hasAttemptedSubmit, isTrue);
    expect(repository.calls, 0);
    expect(cubit.state.submission.isInProgress, isFalse);
  });

  test('a valid form reaches the repository with trimmed values', () async {
    cubit
      ..phoneChanged('  01012345678  ')
      ..passwordChanged('dawaa1234');

    await cubit.submit(isFormValid: true);

    expect(repository.lastCredentials?.phone, '01012345678');
    // The password is sent exactly as typed: trimming it would change a
    // password that legitimately ends in a space.
    expect(repository.lastCredentials?.password, 'dawaa1234');
    expect(cubit.state.submission.isSucceeded, isTrue);
    expect(cubit.state.outcome?.isActive, isTrue);
  });

  test('a second submit while one is in flight is ignored', () async {
    cubit
      ..phoneChanged('01012345678')
      ..passwordChanged('dawaa1234');

    final first = cubit.submit(isFormValid: true);
    // The button detaches its callback while loading; this is the path the
    // keyboard's "done" key takes, which the button cannot guard.
    final second = cubit.submit(isFormValid: true);
    await Future.wait(<Future<void>>[first, second]);

    expect(repository.calls, 1);
  });

  test('a validation failure becomes one message per field', () async {
    repository.answer = (_) => const FailureResult(
      ValidationFailure(
        fieldErrors: <String, List<String>>{
          LoginFields.phone: <String>['first', 'second'],
        },
      ),
    );
    cubit
      ..phoneChanged('01012345678')
      ..passwordChanged('dawaa1234');

    await cubit.submit(isFormValid: true);

    // The first message only: a field that lists two is a field nobody reads.
    expect(cubit.state.fieldErrors[LoginFields.phone], 'first');
  });

  test('editing a field clears the message the backend put on it', () async {
    repository.answer = (_) => const FailureResult(
      ValidationFailure(
        fieldErrors: <String, List<String>>{
          LoginFields.phone: <String>['no account with this number'],
        },
      ),
    );
    cubit
      ..phoneChanged('01000000000')
      ..passwordChanged('dawaa1234');
    await cubit.submit(isFormValid: true);
    expect(cubit.state.fieldErrors, isNotEmpty);

    cubit.phoneChanged('01012345678');

    expect(cubit.state.fieldErrors, isEmpty);
  });

  test(
    'wrong credentials surface as a failure, not as an account status',
    () async {
      repository.answer = (_) =>
          const FailureResult(UnauthorizedFailure(serverMessage: 'wrong'));
      cubit
        ..phoneChanged('01012345678')
        ..passwordChanged('nope');

      await cubit.submit(isFormValid: true);

      expect(cubit.state.submission.isFailed, isTrue);
      expect(cubit.state.outcome, isNull);
      // Nothing to retry: the same credentials will be refused again.
      expect(cubit.state.submission.failureOrNull?.isRetryable, isFalse);
    },
  );

  test('a server failure is offered a retry, and the retry succeeds', () async {
    repository.answer = (attempt) => attempt == 0
        ? const FailureResult(ServerFailure(statusCode: 503))
        : const Success(_active);
    cubit
      ..phoneChanged('01009999999')
      ..passwordChanged('dawaa1234');

    await cubit.submit(isFormValid: true);
    expect(cubit.state.submission.failureOrNull?.isRetryable, isTrue);

    await cubit.submit(isFormValid: true);

    expect(cubit.state.submission.isSucceeded, isTrue);
    expect(repository.calls, 2);
  });

  test('acknowledging a result keeps what was typed', () async {
    cubit
      ..phoneChanged('01012345678')
      ..passwordChanged('dawaa1234');
    await cubit.submit(isFormValid: true);

    cubit.acknowledgeSubmission();

    expect(cubit.state.submission.isSucceeded, isFalse);
    expect(cubit.state.phone, '01012345678');
    expect(cubit.state.password, 'dawaa1234');
  });

  test('dismissing a failure clears the banner and nothing else', () async {
    repository.answer = (_) => const FailureResult(NetworkFailure());
    cubit
      ..phoneChanged('01012345678')
      ..passwordChanged('dawaa1234');
    await cubit.submit(isFormValid: true);

    cubit.dismissFailure();

    expect(cubit.state.submission.isFailed, isFalse);
    expect(cubit.state.phone, '01012345678');
  });
}
