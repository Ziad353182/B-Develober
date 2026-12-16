import '../../domain/entities/login_outcome.dart';
import '../../domain/entities/pharmacist_credentials.dart';

/// The sign-in endpoint, as the feature needs it.
///
/// It takes and returns the feature's own types rather than request and
/// response models. **No API contract for sign-in exists yet**, so a model
/// with JSON keys on it would be an invented contract. When the contract
/// arrives, the real implementation declares its own request and response
/// models, maps them here, and nothing above this line changes.
///
/// Implementations throw `AppException`; catching is the repository's job.
abstract interface class AuthRemoteDataSource {
  Future<LoginOutcome> signIn(PharmacistCredentials credentials);
}
