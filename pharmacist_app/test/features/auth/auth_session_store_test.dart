import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/features/auth/data/datasources/auth_session_store.dart';
import 'package:pharmacist_app/features/auth/domain/entities/auth_session.dart';

import '../../support/test_harness.dart';

AuthSession session({DateTime? expiresAt}) => AuthSession(
  accessToken: 'access',
  refreshToken: 'refresh',
  accessTokenExpiresAtUtc: expiresAt ?? DateTime.utc(2030, 5, 4, 3, 2, 1),
  permissions: const <String>['pharmacy.profile.read'],
  user: const AuthenticatedUser(
    id: '00000000-0000-4000-8000-000000000001',
    userName: 'sara',
    firstName: 'Sara',
    lastName: 'Mohamed',
    phoneNumber: '01212345678',
    email: 'sara@example.com',
    accountType: AccountType.pharmacy,
    isActive: true,
  ),
);

void main() {
  late InMemorySecureStorage storage;
  late AuthSessionStore store;

  setUp(() {
    storage = InMemorySecureStorage();
    store = AuthSessionStore(storage);
  });

  test('reads back nothing when signed out', () async {
    expect(await store.read(), isNull);
  });

  test('a written session survives a round trip whole', () async {
    await store.write(session());
    final restored = await store.read();

    expect(restored, isNotNull);
    expect(restored!.accessToken, 'access');
    expect(restored.refreshToken, 'refresh');
    expect(restored.accessTokenExpiresAtUtc, DateTime.utc(2030, 5, 4, 3, 2, 1));
    expect(restored.permissions, <String>['pharmacy.profile.read']);
    expect(restored.user.email, 'sara@example.com');
    expect(restored.user.accountType, AccountType.pharmacy);
    expect(restored.user.isActive, isTrue);
  });

  test('the expiry comes back as UTC, not local time', () async {
    // Written as UTC and parsed back as UTC: a session that silently shifted
    // by the device's offset would be judged expired hours early or late.
    await store.write(session());
    final restored = await store.read();

    expect(restored!.accessTokenExpiresAtUtc.isUtc, isTrue);
  });

  test('nothing is stored outside the one secure key', () async {
    await store.write(session());

    expect(storage.values.keys, <String>['auth.session']);
  });

  test('clearing removes the session', () async {
    await store.write(session());
    await store.clear();

    expect(await store.read(), isNull);
    expect(storage.values, isEmpty);
  });

  test('a corrupt entry reads as signed out and is thrown away', () async {
    // The only sensible answer to an unreadable session is to sign in again.
    // Crashing on launch is a worse way to say that.
    storage.values['auth.session'] = 'not json';

    expect(await store.read(), isNull);
    expect(storage.values, isEmpty);
  });

  test('an unknown account type reads back as null, not as a guess', () async {
    storage.values['auth.session'] =
        '{"accessToken":"a","refreshToken":"r",'
        '"accessTokenExpiresAtUtc":"2030-01-01T00:00:00Z","permissions":[],'
        '"user":{"id":"i","userName":"u","firstName":"f","lastName":"l",'
        '"phoneNumber":"p","email":null,"accountType":99,"isActive":true}}';

    final restored = await store.read();

    expect(restored, isNotNull);
    expect(restored!.user.accountType, isNull);
  });

  test('an expired token is reported as expired', () {
    final past = session(expiresAt: DateTime.utc(2020));

    expect(past.isAccessTokenExpired(now: DateTime.utc(2021)), isTrue);
    expect(past.isAccessTokenExpired(now: DateTime.utc(2019)), isFalse);
  });
}
