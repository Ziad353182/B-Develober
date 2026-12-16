import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/app_exception.dart';
import 'package:pharmacist_app/features/auth/data/datasources/demo_auth_remote_data_source.dart';
import 'package:pharmacist_app/features/auth/data/datasources/login_fields.dart';
import 'package:pharmacist_app/features/auth/domain/entities/auth_session.dart';
import 'package:pharmacist_app/features/auth/domain/entities/pharmacist_credentials.dart';

/// The stand-in is fabricated, so the thing worth testing is that its
/// documented table is the table it actually implements: a reviewer following
/// the class comment to reach a state must reach that state.
void main() {
  const source = DemoAuthRemoteDataSource(latency: Duration.zero);

  PharmacistCredentials credentials(
    String phone, {
    String password = DemoAuthRemoteDataSource.demoPassword,
  }) => PharmacistCredentials(emailOrPhone: phone, password: password);

  test('a phone ending 0000 is rejected per field', () async {
    await expectLater(
      source.signIn(credentials('01000000000')),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.fieldErrors.keys,
          'the fields it names',
          contains(LoginFields.emailOrPhone),
        ),
      ),
    );
  });

  test('a phone ending 7777 loses the connection', () async {
    await expectLater(
      source.signIn(credentials('01007777777')),
      throwsA(isA<NetworkException>()),
    );
  });

  test('a phone ending 9999 fails upstream with a retryable status', () async {
    await expectLater(
      source.signIn(credentials('01009999999')),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 503),
      ),
    );
  });

  test('any other password is refused as wrong credentials', () async {
    await expectLater(
      source.signIn(credentials('01012345678', password: 'not-the-one')),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('wrong credentials are refused before anything else', () async {
    await expectLater(
      source.signIn(credentials('01001111111', password: 'not-the-one')),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('an identifier ending 1111 is an inactive account, and so a 401', () {
    // Section 3.1.7 of the API contract: 401 covers wrong credentials *and*
    // an account that is not active, with one generic message. The demo
    // source has to behave the same way, or the screens get built against a
    // distinction the backend will never make.
    expect(
      source.signIn(credentials('01001111111')),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('an identifier ending 3333 is locked — 423', () async {
    await expectLater(
      source.signIn(credentials('01003333333')),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 423),
      ),
    );
  });

  test('anything else signs in and returns a usable session', () async {
    final session = await source.signIn(credentials('01012345678'));

    expect(session.accessToken, isNotEmpty);
    expect(session.refreshToken, isNotEmpty);
    expect(session.user.isActive, isTrue);
    expect(session.user.accountType, AccountType.pharmacy);
    expect(session.isAccessTokenExpired(), isFalse);
  });

  test('Arabic-Indic digits reach the same scenario as Western ones', () {
    // The field accepts both scripts, so a reviewer typing on an Arabic
    // keyboard must not silently land on a different outcome.
    expect(
      source.signIn(
        credentials(
          '\u0660\u0661\u0660\u0660\u0663\u0663\u0663\u0663\u0663\u0663\u0663',
        ),
      ),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 423),
      ),
    );
  });

  test('refresh returns a fresh session', () async {
    final session = await source.refreshSession('demo-refresh-token');

    expect(session.accessToken, isNotEmpty);
    expect(session.isAccessTokenExpired(), isFalse);
  });

  test('refreshing with an empty token is a 401', () {
    expect(source.refreshSession(''), throwsA(isA<UnauthorizedException>()));
  });
}
