import '../../domain/entities/auth_session.dart';
import '../../domain/entities/pharmacist_credentials.dart';

/// The authentication endpoints, as the feature needs them.
///
/// Mirrors sections 3.1 to 3.3 of the API contract. Implementations throw
/// `AppException`; catching is the repository's job.
///
/// Password recovery is **not** on this interface. The contract's endpoint
/// map (section 1.2) lists seven endpoints and none of them resets a
/// password, so there is nothing for a method here to call. The recovery
/// screen's port lives on [AuthRepository] and is still served by the demo
/// implementation only.
abstract interface class AuthRemoteDataSource {
  /// `POST /api/auth/login`.
  Future<AuthSession> signIn(PharmacistCredentials credentials);

  /// `POST /api/auth/refresh`. The backend rotates the refresh token on every
  /// successful call (section 3.2.3), so the returned session replaces the
  /// stored one whole.
  Future<AuthSession> refreshSession(String refreshToken);

  /// `POST /api/auth/logout`.
  Future<void> signOut(String userId);

  /// Starts password recovery. Completes on success, throws otherwise.
  ///
  /// No endpoint backs this. It exists so the recovery screen has a port to
  /// talk to; only the demo implementation answers it.
  Future<void> requestPasswordReset(String phone);
}
