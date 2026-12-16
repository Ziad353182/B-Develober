import '../../../../core/error/app_exception.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../../domain/entities/login_outcome.dart';
import '../../domain/entities/pharmacist_credentials.dart';
import 'auth_remote_data_source.dart';
import 'login_fields.dart';

/// A stand-in for the sign-in endpoint. **Nothing here is real.**
///
/// The backend's authentication API does not exist yet, so this data source
/// fabricates its answers in order to make the flow operable end to end. It is
/// behind [AuthRemoteDataSource] like any other data source, and deleting this
/// file plus its line in `auth_module.dart` removes every invented behaviour
/// from the feature at once.
///
/// It deliberately invents **no request format**: it never serialises the
/// credentials, because a field name written here would be a guess at a
/// contract. It also never returns a token, for the same reason.
///
/// ### Which answer you get
///
/// The outcome is chosen from the phone number, so a reviewer can reach every
/// state on demand instead of guessing until one happens. The same convention
/// as `DemoRegistrationRemoteDataSource`, which keys off the licence number.
///
/// | Phone number ends with | What happens                                  |
/// | ---------------------- | --------------------------------------------- |
/// | `0000`                 | rejected per field, as a 422 would be          |
/// | `1111`                 | the account was not approved, with notes       |
/// | `2222`                 | the account is still awaiting approval         |
/// | `7777`                 | no connection, which the screen offers to retry|
/// | `9999`                 | a 503, which the screen offers to retry        |
/// | anything else          | signed in, when the password is [demoPassword] |
///
/// Any other password is refused as wrong credentials, which is the one
/// outcome that must not be reachable by accident.
class DemoAuthRemoteDataSource implements AuthRemoteDataSource {
  const DemoAuthRemoteDataSource({
    this.latency = const Duration(milliseconds: 1600),
  });

  /// The only password this stand-in accepts. Not a secret and not a
  /// credential: it exists so the demo has one path that succeeds.
  static const String demoPassword = 'dawaa1234';

  /// How long the fabricated request appears to take. Long enough that the
  /// button's loading state is actually seen.
  final Duration latency;

  @override
  Future<LoginOutcome> signIn(PharmacistCredentials credentials) async {
    await Future<void>.delayed(latency);

    final phone = credentials.phone.trim().withWesternDigits;

    if (phone.endsWith('0000')) {
      throw const ValidationException(
        'Demo data source: simulated per-field rejection.',
        serverMessage: 'بعض البيانات غير مقبولة. راجع الحقول المحددة بالأسفل.',
        fieldErrors: <String, List<String>>{
          LoginFields.phone: <String>['لا يوجد حساب مسجّل بهذا الرقم.'],
        },
      );
    }

    if (phone.endsWith('7777')) {
      throw const NetworkException(
        'Demo data source: simulated loss of connection.',
      );
    }

    if (phone.endsWith('9999')) {
      throw const ServerException(
        'Demo data source: simulated upstream failure.',
        statusCode: 503,
      );
    }

    if (credentials.password != demoPassword) {
      throw const UnauthorizedException(
        'Demo data source: simulated wrong credentials.',
        serverMessage: 'رقم الهاتف أو كلمة المرور غير صحيحة.',
      );
    }

    if (phone.endsWith('1111')) {
      return const LoginOutcome(
        status: PharmacistAccountStatus.notApproved,
        administrationNote:
            'صورة الترخيص غير واضحة. يرجى رفع صورة أوضح لجميع بيانات الترخيص.',
      );
    }

    if (phone.endsWith('2222')) {
      return const LoginOutcome(
        status: PharmacistAccountStatus.pendingApproval,
      );
    }

    return const LoginOutcome(status: PharmacistAccountStatus.active);
  }
}
