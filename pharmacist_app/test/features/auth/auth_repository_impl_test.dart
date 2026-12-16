import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/app_exception.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/error/failure_mapper.dart';
import 'package:pharmacist_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:pharmacist_app/features/auth/data/datasources/auth_session_store.dart';
import 'package:pharmacist_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:pharmacist_app/features/auth/domain/entities/auth_session.dart';
import 'package:pharmacist_app/features/auth/domain/entities/pharmacist_credentials.dart';

import '../../support/test_harness.dart';

class _FakeRemote implements AuthRemoteDataSource {
  _FakeRemote(this.onSignIn);

  AuthSession Function() onSignIn;
  int signInCalls = 0;

  @override
  Future<AuthSession> signIn(PharmacistCredentials credentials) async {
    signInCalls++;
    return onSignIn();
  }

  @override
  Future<AuthSession> refreshSession(String refreshToken) async =>
      throw UnimplementedError();
  @override
  Future<void> signOut(String userId) async => throw UnimplementedError();
  @override
  Future<void> requestPasswordReset(String phone) async =>
      throw UnimplementedError();
}

AuthSession theSession = AuthSession(
  accessToken: 'the-access-token',
  refreshToken: 'the-refresh-token',
  accessTokenExpiresAtUtc: DateTime.utc(2030),
  user: const AuthenticatedUser(
    id: 'i',
    userName: 'u',
    firstName: 'Sara',
    lastName: 'Mohamed',
    phoneNumber: '01212345678',
    accountType: AccountType.pharmacy,
    isActive: true,
  ),
);

void main() {
  late InMemorySecureStorage storage;
  late AuthSessionStore store;

  AuthRepositoryImpl build(_FakeRemote remote) =>
      AuthRepositoryImpl(remote, const FailureMapper(), store);

  const credentials = PharmacistCredentials(
    emailOrPhone: 'sara@example.com',
    password: 'Password123',
  );

  setUp(() {
    storage = InMemorySecureStorage();
    store = AuthSessionStore(storage);
  });

  test('a successful sign-in stores the session', () async {
    // The regression this guards: the session used to be handed to the
    // screen and dropped. The app looked signed in while `readAccessToken`
    // still answered null, so every authenticated request would have gone
    // out without a token.
    final result = await build(_FakeRemote(() => theSession))
        .signIn(credentials);

    expect(result.isSuccess, isTrue);

    final stored = await store.read();
    expect(stored, isNotNull);
    expect(stored!.accessToken, 'the-access-token');
    expect(stored.refreshToken, 'the-refresh-token');
  });

  test('a failed sign-in stores nothing', () async {
    final remote = _FakeRemote(
      () => throw const UnauthorizedException('wrong'),
    );

    final result = await build(remote).signIn(credentials);

    expect(result.isSuccess, isFalse);
    expect(await store.read(), isNull);
    expect(storage.values, isEmpty);
  });

  test('a failed sign-in does not overwrite an existing session', () async {
    await store.write(theSession);
    final remote = _FakeRemote(() => throw const NetworkException('offline'));

    await build(remote).signIn(credentials);

    expect((await store.read())!.accessToken, 'the-access-token');
  });

  test('an exception becomes a Failure rather than escaping', () async {
    final remote = _FakeRemote(
      () => throw const ServerException('boom', statusCode: 503),
    );

    final result = await build(remote).signIn(credentials);

    result.fold(
      onSuccess: (_) => fail('expected a failure'),
      onFailure: (failure) {
        expect(failure, isA<ServerFailure>());
        expect(failure.isRetryable, isTrue);
      },
    );
  });
}
