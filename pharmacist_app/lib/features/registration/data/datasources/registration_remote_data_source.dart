import '../../domain/entities/pharmacy_registration.dart';
import '../../domain/entities/registration_outcome.dart';

/// The registration endpoint, as the feature needs it.
///
/// It takes and returns the feature's own types rather than request and
/// response models. **No API contract for registration exists yet**, so a
/// model with JSON keys on it would be an invented contract — the one thing
/// this project does not do. When the contract arrives, the real
/// implementation declares its own request and response models, maps them
/// here, and nothing above this line changes.
///
/// Implementations throw `AppException`; catching is the repository's job.
abstract interface class RegistrationRemoteDataSource {
  Future<RegistrationOutcome> submit(PharmacyRegistration registration);
}
