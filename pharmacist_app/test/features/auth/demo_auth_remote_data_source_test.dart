import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/app_exception.dart';
import 'package:pharmacist_app/features/auth/data/datasources/demo_auth_remote_data_source.dart';
import 'package:pharmacist_app/features/auth/data/datasources/login_fields.dart';
import 'package:pharmacist_app/features/auth/domain/entities/login_outcome.dart';
import 'package:pharmacist_app/features/auth/domain/entities/pharmacist_credentials.dart';

/// The stand-in is fabricated, so the thing worth testing is that its
/// documented table is the table it actually implements: a reviewer following
/// the class comment to reach a state must reach that state.
void main() {
  const source = DemoAuthRemoteDataSource(latency: Duration.zero);

  PharmacistCredentials credentials(
    String phone, {
    String password = DemoAuthRemoteDataSource.demoPassword,
  }) => PharmacistCredentials(phone: phone, password: password);

  test('a phone ending 0000 is rejected per field', () async {
    await expectLater(
      source.signIn(credentials('01000000000')),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.fieldErrors.keys,
          'the fields it names',
          contains(LoginFields.phone),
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

  test('wrong credentials are checked before the account status', () async {
    // Otherwise a reviewer reaching for the "not approved" scenario with the
    // wrong password would be told the account is not approved, which is a
    // different thing from the backend refusing them.
    await expectLater(
      source.signIn(credentials('01001111111', password: 'not-the-one')),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test(
    'a phone ending 1111 belongs to an account that was not approved',
    () async {
      final outcome = await source.signIn(credentials('01001111111'));

      expect(outcome.status, PharmacistAccountStatus.notApproved);
      expect(outcome.administrationNote, isNotNull);
    },
  );

  test('a phone ending 2222 is still awaiting approval', () async {
    final outcome = await source.signIn(credentials('01002222222'));

    expect(outcome.status, PharmacistAccountStatus.pendingApproval);
  });

  test('anything else signs in', () async {
    final outcome = await source.signIn(credentials('01012345678'));

    expect(outcome.status, PharmacistAccountStatus.active);
    expect(outcome.isActive, isTrue);
  });

  test('Arabic-Indic digits reach the same scenario as Western ones', () async {
    // The field accepts both scripts, so a reviewer typing on an Arabic
    // keyboard must not silently land on a different outcome.
    final outcome = await source.signIn(credentials('٠١٠٠٢٢٢٢٢٢٢'));

    expect(outcome.status, PharmacistAccountStatus.pendingApproval);
  });
}
