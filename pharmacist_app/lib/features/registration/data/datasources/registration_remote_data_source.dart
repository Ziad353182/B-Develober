import '../../domain/entities/pharmacy_registration.dart';
import '../../domain/entities/registration_outcome.dart';

/// The registration endpoint, as the feature needs it.
///
/// It takes and returns the feature's own types rather than request and
/// response models.
///
/// **The contract exists but this flow cannot use it yet.**
/// `POST /api/pharmacies/register` takes `CreatePharamactDto` (API contract,
/// section 6.1.1), which requires roughly ten values the approved
/// registration screen does not collect — an email address above all, which
/// is mandatory — while the screen's licence *number* has no field in the
/// DTO at all. Writing a request model now would mean inventing the missing
/// values.
///
/// The blocker is a product decision about the form, not an implementation
/// detail. See `docs/api-contract-gaps.md`, section 4.2. Until it is made
/// the only implementation is the demo one.
///
/// Implementations throw `AppException`; catching is the repository's job.
abstract interface class RegistrationRemoteDataSource {
  Future<RegistrationOutcome> submit(PharmacyRegistration registration);
}
