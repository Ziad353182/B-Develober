import '../../../../core/result/result.dart';
import '../entities/auth_session.dart';
import '../entities/pharmacist_credentials.dart';
import '../usecases/request_password_reset.dart';

/// The authentication feature's one way out of the application.
///
/// Returns a `Result` rather than throwing, so the cubit handles failure as
/// part of the signature. The implementation is the only place an exception
/// becomes a `Failure`.
///
/// **No session or token appears in this signature.** What a successful
/// sign-in returns — a bearer token, a refresh token, their lifetimes — is a
/// contract that does not exist yet, and `AuthTokenProvider` in the core is
/// where it will be stored when it does. Declaring a shape for it now would be
/// a guess written into the domain.
abstract interface class AuthRepository {
  /// Signs a pharmacist in.
  Future<Result<AuthSession>> signIn(PharmacistCredentials credentials);

  /// Starts password recovery for a phone number.
  ///
  /// Returns no value: see [RequestPasswordReset] for why the recovery
  /// mechanism cannot be modelled yet.
  Future<Result<void>> requestPasswordReset(String phone);
}
