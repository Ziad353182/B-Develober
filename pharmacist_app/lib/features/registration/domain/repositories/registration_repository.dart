import '../../../../core/result/result.dart';
import '../entities/pharmacy_registration.dart';
import '../entities/registration_outcome.dart';

/// The registration feature's one way out of the application.
///
/// Returns a `Result` rather than throwing, so the cubit handles failure as
/// part of the signature. The implementation is the only place an exception
/// becomes a `Failure`.
abstract interface class RegistrationRepository {
  /// Submits a pharmacy for review.
  Future<Result<RegistrationOutcome>> submit(PharmacyRegistration registration);
}
