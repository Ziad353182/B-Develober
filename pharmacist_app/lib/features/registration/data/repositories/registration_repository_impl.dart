import '../../../../core/error/failure_mapper.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/pharmacy_registration.dart';
import '../../domain/entities/registration_outcome.dart';
import '../../domain/repositories/registration_repository.dart';
import '../datasources/registration_remote_data_source.dart';

/// Turns the data source's exceptions into failures and nothing else.
///
/// Deliberately thin. It holds no rule of its own: whether a licence number
/// is acceptable, whether a pharmacy may register twice, and what happens to
/// a submission after it is made are the backend's decisions, and a copy of
/// any of them here would be a second place to keep them in step.
class RegistrationRepositoryImpl implements RegistrationRepository {
  const RegistrationRepositoryImpl(this._remote, this._failureMapper);

  final RegistrationRemoteDataSource _remote;
  final FailureMapper _failureMapper;

  @override
  Future<Result<RegistrationOutcome>> submit(
    PharmacyRegistration registration,
  ) async {
    try {
      return Success<RegistrationOutcome>(await _remote.submit(registration));
    } on Object catch (error) {
      // The one place an exception becomes a Failure.
      return FailureResult<RegistrationOutcome>(_failureMapper.map(error));
    }
  }
}
