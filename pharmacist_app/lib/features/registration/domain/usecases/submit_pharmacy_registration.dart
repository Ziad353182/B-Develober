import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/pharmacy_registration.dart';
import '../entities/registration_outcome.dart';
import '../repositories/registration_repository.dart';

/// Sends a filled-in registration for review.
class SubmitPharmacyRegistration
    implements UseCase<RegistrationOutcome, PharmacyRegistration> {
  const SubmitPharmacyRegistration(this._repository);

  final RegistrationRepository _repository;

  @override
  Future<Result<RegistrationOutcome>> call(PharmacyRegistration input) =>
      _repository.submit(input);
}
