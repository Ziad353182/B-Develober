import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/app_exception.dart';
import 'package:pharmacist_app/core/network/token_refresh_coordinator.dart';
import 'package:pharmacist_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:pharmacist_app/features/auth/data/datasources/auth_session_store.dart';
import 'package:pharmacist_app/features/auth/data/repositories/session_token_provider.dart';
import 'package:pharmacist_app/features/auth/domain/entities/auth_session.dart';
import 'package:pharmacist_app/features/auth/domain/entities/pharmacist_credentials.dart';

import '../../support/test_harness.dart';

class _FakeRemote implements AuthRemoteDataSource {
  _FakeRemote(this.answer);

  AuthSession Function(String refreshToken) answer;
  String? lastRefreshToken;

  @override
  Future<AuthSession> refreshSession(String refreshToken) async {
    lastRefreshToken = refreshToken;
    return answer(refreshToken);
  }

  @override
  Future<AuthSession> signIn(PharmacistCredentials c) async =>
      throw UnimplementedError();
  @override
  Future<void> signOut(String userId) async => throw UnimplementedError();
  @override
  Future<void> requestPasswordReset(String phone) async =>
      throw UnimplementedError();
}

AuthSession sessionWith({
  String access = 'access',
  String refresh = 'refresh',
}) => AuthSession(
  accessToken: access,
  refreshToken: refresh,
  accessTokenExpiresAtUtc: DateTime.utc(2030),
  user: const AuthenticatedUser(
    id: 'i',
    userName: 'u',
    firstName: 'f',
    lastName: 'l',
    phoneNumber: '01212345678',
    accountType: AccountType.pharmacy,
    isActive: true,
  ),
);

void main() {
  late InMemorySecureStorage storage;
  late AuthSessionStore store;

  SessionTokenProvider build(_FakeRemote remote) =>
      SessionTokenProvider(store, remote, SilentLogger());

  setUp(() {
    storage = InMemorySecureStorage();
    store = AuthSessionStore(storage);
  });

  test('reports no token when signed out', () async {
    final provider = build(_FakeRemote((_) => sessionWith()));

    expect(await provider.readAccessToken(), isNull);
  });

  test('hands the interceptor the stored access token', () async {
    await store.write(sessionWith(access: 'the-token'));
    final provider = build(_FakeRemote((_) => sessionWith()));

    expect(await provider.readAccessToken(), 'the-token');
  });

  test('a refresh with no session is an expired session', () async {
    final provider = build(_FakeRemote((_) => sessionWith()));

    expect(await provider.refresh(), TokenRefreshOutcome.sessionExpired);
  });

  test('a successful refresh replaces the whole session', () async {
    // The backend rotates the refresh token on every call (section 3.2.3),
    // so keeping the old one would present a consumed token next time.
    await store.write(sessionWith(access: 'old', refresh: 'old-refresh'));
    final remote = _FakeRemote(
      (_) => sessionWith(access: 'new', refresh: 'new-refresh'),
    );

    expect(await build(remote).refresh(), TokenRefreshOutcome.renewed);
    expect(remote.lastRefreshToken, 'old-refresh');

    final stored = await store.read();
    expect(stored!.accessToken, 'new');
    expect(stored.refreshToken, 'new-refresh');
  });

  test('a rejected refresh token signs the pharmacist out', () async {
    await store.write(sessionWith());
    final remote = _FakeRemote((_) => throw const UnauthorizedException('no'));

    expect(await build(remote).refresh(), TokenRefreshOutcome.sessionExpired);
    expect(await store.read(), isNull);
  });

  test('a dead connection keeps the session', () async {
    // The distinction that matters. Signing a pharmacist out every time the
    // pharmacy's Wi-Fi drops would make the app unusable.
    await store.write(sessionWith());
    final remote = _FakeRemote((_) => throw const NetworkException('offline'));

    expect(await build(remote).refresh(), TokenRefreshOutcome.failed);
    expect(await store.read(), isNotNull);
  });

  test('a 500 also keeps the session', () async {
    await store.write(sessionWith());
    final remote = _FakeRemote(
      (_) => throw const ServerException('boom', statusCode: 500),
    );

    expect(await build(remote).refresh(), TokenRefreshOutcome.failed);
    expect(await store.read(), isNotNull);
  });

  test('being told the session expired clears it', () async {
    await store.write(sessionWith());
    await build(_FakeRemote((_) => sessionWith())).onSessionExpired();

    expect(await store.read(), isNull);
  });
}
