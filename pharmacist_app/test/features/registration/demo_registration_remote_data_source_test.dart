import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/app_exception.dart';
import 'package:pharmacist_app/features/registration/data/datasources/demo_registration_remote_data_source.dart';
import 'package:pharmacist_app/features/registration/data/datasources/registration_fields.dart';
import 'package:pharmacist_app/features/registration/domain/entities/pharmacy_registration.dart';
import 'package:pharmacist_app/features/registration/domain/entities/registration_outcome.dart';

/// Pins the demo data source's documented behaviour.
///
/// Not a test of a requirement — there is no requirement here, the endpoint
/// does not exist. It is a test that the reviewer's shortcuts work: the table
/// in the class's own comment promises that a licence number ending in
/// `0000`, `9999` or `1111` reaches a particular state, and a reviewer
/// following that table deserves to find it true.
void main() {
  const source = DemoRegistrationRemoteDataSource(latency: Duration.zero);

  PharmacyRegistration registration(String licence) => PharmacyRegistration(
    pharmacyName: 'صيدلية النور',
    pharmacistName: 'منة علوان',
    phone: '01012345678',
    licenceNumber: licence,
    password: 'Passw0rd!',
    acceptedTerms: true,
  );

  test(
    'an ordinary licence number is accepted and left under review',
    () async {
      final outcome = await source.submit(registration('12345'));

      expect(outcome.status, RegistrationStatus.underReview);
      expect(outcome.reference, startsWith('DEMO-'));
      expect(outcome.administrationNote, isNull);
    },
  );

  test('a licence ending in 1111 comes back with reviewer notes', () async {
    final outcome = await source.submit(registration('991111'));

    expect(outcome.status, RegistrationStatus.rejected);
    expect(outcome.administrationNote, isNotNull);
  });

  test('a licence ending in 0000 is rejected per field', () async {
    await expectLater(
      source.submit(registration('120000')),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.fieldErrors.keys,
          'the fields it names',
          containsAll(<String>[
            RegistrationFields.licenceNumber,
            RegistrationFields.phone,
          ]),
        ),
      ),
    );
  });

  test('a licence ending in 9999 fails upstream, retryably', () async {
    await expectLater(
      source.submit(registration('129999')),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status code', 503),
      ),
    );
  });

  test('surrounding whitespace does not hide a trigger', () async {
    final outcome = await source.submit(registration('  121111  '));

    expect(outcome.status, RegistrationStatus.rejected);
  });

  test('the latency it is given is the latency it takes', () async {
    const slow = DemoRegistrationRemoteDataSource(
      latency: Duration(milliseconds: 40),
    );
    final watch = Stopwatch()..start();

    await slow.submit(registration('12345'));

    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(35));
  });
}
