import '../../../../core/result/result.dart';
import '../entities/login_outcome.dart';
import '../entities/pharmacist_credentials.dart';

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
  Future<Result<LoginOutcome>> signIn(PharmacistCredentials credentials);
}
