import '../../../../core/error/app_exception.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/pharmacist_credentials.dart';
import 'auth_remote_data_source.dart';
import 'login_fields.dart';

/// A stand-in for the authentication endpoints. **Nothing here is real.**
///
/// The contract exists but the endpoints do not: section 10, point 1 records
/// that the backend project still holds only `WeatherForecastController`, and
/// point 4 that no JWT service is configured. Until a base URL answers, this
/// data source fabricates the responses so the flow is operable end to end.
///
/// It is behind [AuthRemoteDataSource] like any other data source. Deleting
/// this file and its line in `auth_module.dart` removes every invented
/// behaviour from the feature at once.
///
/// What it fabricates is now **shaped by the contract** rather than invented:
/// the tokens it returns have the fields of `LoginResponseDto`, and the
/// failures it throws are the status codes section 3.1.7 lists.
///
/// ### Which answer you get
///
/// Keyed off the last four digits of the identifier, so a reviewer can reach
/// every state on demand. The same convention as
/// `DemoRegistrationRemoteDataSource`, which keys off the licence number.
///
/// | Identifier ends with | What happens                                     |
/// | -------------------- | ------------------------------------------------ |
/// | `0000`               | 400, rejected per field                           |
/// | `1111`               | 401 — the account exists but is not active        |
/// | `3333`               | 423, the account is temporarily locked            |
/// | `7777`               | no connection, which the screen offers to retry   |
/// | `9999`               | a 503, which the screen offers to retry           |
/// | anything else        | signed in, when the password is [demoPassword]    |
///
/// `1111` is worth reading twice. It used to return "awaiting approval" and
/// "not approved" as outcomes of a *successful* sign-in. The contract does
/// not work that way: section 3.1.7 gives 401 for "wrong credentials **or an
/// inactive account**", with a deliberately generic message (section 3.1.6,
/// step 4). A pharmacist whose pharmacy is still `Pending` therefore cannot
/// be told so at sign-in — see `docs/authentication-feature.md`.
///
/// ### Password recovery
///
/// [requestPasswordReset] has no endpoint behind it at all. It keeps its own
/// suffixes so the screen can be reviewed, and that is its only purpose.
class DemoAuthRemoteDataSource implements AuthRemoteDataSource {
  const DemoAuthRemoteDataSource({
    this.latency = const Duration(milliseconds: 1600),
  });

  /// The only password this stand-in accepts. Not a secret and not a
  /// credential: it exists so the demo has one path that succeeds. Eight
  /// characters, because the contract's `MinLength(8)` applies.
  static const String demoPassword = 'dawaa1234';

  /// How long the fabricated request appears to take. Long enough that the
  /// button's loading state is actually seen.
  final Duration latency;

  @override
  Future<AuthSession> signIn(PharmacistCredentials credentials) async {
    await Future<void>.delayed(latency);

    final identifier = credentials.emailOrPhone.trim().withWesternDigits;

    _failOnSuffix(identifier);

    if (credentials.password != demoPassword) {
      throw const UnauthorizedException(
        'Demo data source: simulated wrong credentials.',
        serverMessage: 'بيانات الدخول غير صحيحة.',
      );
    }

    if (identifier.endsWith('1111')) {
      // Section 3.1.7: an inactive account and a wrong password are the same
      // 401, with the same message. That is the contract, not a shortcut.
      throw const UnauthorizedException(
        'Demo data source: simulated inactive account.',
        serverMessage: 'بيانات الدخول غير صحيحة.',
      );
    }

    return _session(identifier);
  }

  @override
  Future<AuthSession> refreshSession(String refreshToken) async {
    await Future<void>.delayed(latency);

    if (refreshToken.isEmpty) {
      throw const UnauthorizedException(
        'Demo data source: simulated expired refresh token.',
      );
    }

    return _session('01000000000');
  }

  @override
  Future<void> signOut(String userId) async => Future<void>.delayed(latency);

  @override
  Future<void> requestPasswordReset(String phone) async {
    await Future<void>.delayed(latency);
    _failOnSuffix(phone.trim().withWesternDigits);
  }

  /// The failures that are the same whichever call is being faked.
  void _failOnSuffix(String identifier) {
    if (identifier.endsWith('0000')) {
      throw const ValidationException(
        'Demo data source: simulated per-field rejection.',
        serverMessage: 'بعض البيانات غير مقبولة. راجع الحقول المحددة بالأسفل.',
        fieldErrors: <String, List<String>>{
          LoginFields.emailOrPhone: <String>[
            'لا يوجد حساب مسجّل بهذه البيانات.',
          ],
        },
      );
    }

    if (identifier.endsWith('3333')) {
      throw const ServerException(
        'Demo data source: simulated locked account.',
        statusCode: 423,
        serverMessage: 'الحساب مقفول مؤقتًا. حاول بعد قليل.',
      );
    }

    if (identifier.endsWith('7777')) {
      throw const NetworkException(
        'Demo data source: simulated loss of connection.',
      );
    }

    if (identifier.endsWith('9999')) {
      throw const ServerException(
        'Demo data source: simulated upstream failure.',
        statusCode: 503,
      );
    }
  }

  /// A session with the shape of `LoginResponseDto`, and obviously fake
  /// values. The token is not a JWT and will not pass a signature check:
  /// nothing should ever send it anywhere.
  AuthSession _session(String identifier) => AuthSession(
    accessToken: 'demo.access.token',
    refreshToken: 'demo-refresh-token',
    accessTokenExpiresAtUtc: DateTime.now().toUtc().add(
      const Duration(minutes: 30),
    ),
    permissions: const <String>['pharmacy.profile.read'],
    user: AuthenticatedUser(
      id: '00000000-0000-4000-8000-000000000001',
      userName: 'demo.pharmacist',
      firstName: 'صيدلي',
      lastName: 'تجريبي',
      phoneNumber: identifier,
      email: 'demo@example.com',
      accountType: AccountType.pharmacy,
      isActive: true,
    ),
  );
}
