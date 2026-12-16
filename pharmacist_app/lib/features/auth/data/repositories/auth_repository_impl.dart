import '../../../../core/error/failure_mapper.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/login_outcome.dart';
import '../../domain/entities/pharmacist_credentials.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Turns the data source's exceptions into failures and nothing else.
///
/// Deliberately thin. It holds no rule of its own: whether a password is
/// acceptable, how many attempts are allowed and when an account stops being
/// usable are the backend's decisions, and a copy of any of them here would be
/// a second place to keep them in step.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._failureMapper);

  final AuthRemoteDataSource _remote;
  final FailureMapper _failureMapper;

  @override
  Future<Result<LoginOutcome>> signIn(PharmacistCredentials credentials) async {
    try {
      return Success<LoginOutcome>(await _remote.signIn(credentials));
    } on Object catch (error) {
      // The one place an exception becomes a Failure.
      return FailureResult<LoginOutcome>(_failureMapper.map(error));
    }
  }
}
