import 'dart:math';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/pharmacy_registration.dart';
import '../../domain/entities/registration_outcome.dart';
import 'registration_fields.dart';
import 'registration_remote_data_source.dart';

/// A stand-in for the registration endpoint. **Nothing here is real.**
///
/// The backend's registration API does not exist yet, so this data source
/// fabricates its answers in order to make the flow operable end to end. It
/// is the only fabricated thing in the feature, it is behind
/// [RegistrationRemoteDataSource] like any other data source, and deleting
/// this file plus its line in `registration_module.dart` removes every
/// invented behaviour from the app at once.
///
/// It deliberately invents **no request format**: it never serialises the
/// registration, because a field name written here would be a guess at a
/// contract.
///
/// ### Which answer you get
///
/// The outcome is chosen from the licence number, so a reviewer can reach
/// every state on demand instead of submitting until one happens:
///
/// | Licence number ends with | What happens                                |
/// | ------------------------ | ------------------------------------------- |
/// | `0000`                   | rejected per field, as a 422 would be        |
/// | `9999`                   | a 503, which the screen offers to retry      |
/// | `1111`                   | accepted, then sent back with reviewer notes |
/// | anything else            | accepted and left under review               |
class DemoRegistrationRemoteDataSource implements RegistrationRemoteDataSource {
  const DemoRegistrationRemoteDataSource({
    this.latency = const Duration(milliseconds: 1600),
    this.random,
  });

  /// How long the fabricated request appears to take. Long enough that the
  /// submit button's loading state is actually seen.
  final Duration latency;

  /// Supplied by tests so the fabricated reference is predictable.
  final Random? random;

  @override
  Future<RegistrationOutcome> submit(PharmacyRegistration registration) async {
    await Future<void>.delayed(latency);

    final licence = registration.licenceNumber.trim();

    if (licence.endsWith('0000')) {
      throw const ValidationException(
        'Demo data source: simulated per-field rejection.',
        serverMessage: 'بعض البيانات غير مقبولة. راجع الحقول المحددة بالأسفل.',
        fieldErrors: <String, List<String>>{
          RegistrationFields.licenceNumber: <String>[
            'رقم الترخيص غير مسجّل لدى النقابة.',
          ],
          RegistrationFields.phone: <String>['رقم الهاتف مستخدم في حساب آخر.'],
        },
      );
    }

    if (licence.endsWith('9999')) {
      throw const ServerException(
        'Demo data source: simulated upstream failure.',
        statusCode: 503,
      );
    }

    if (licence.endsWith('1111')) {
      return RegistrationOutcome(
        status: RegistrationStatus.rejected,
        reference: _reference(),
        administrationNote:
            'صورة الترخيص غير واضحة. يرجى رفع صورة أوضح لجميع بيانات الترخيص.',
      );
    }

    return RegistrationOutcome(
      status: RegistrationStatus.underReview,
      reference: _reference(),
    );
  }

  String _reference() {
    final source = random ?? Random();
    return 'DEMO-${source.nextInt(900000) + 100000}';
  }
}
