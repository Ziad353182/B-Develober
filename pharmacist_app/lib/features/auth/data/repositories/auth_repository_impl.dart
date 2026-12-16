import '../../../../core/error/failure_mapper.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/pharmacist_credentials.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/auth_session_store.dart';

/// Turns the data source's exceptions into failures, and owns the one side
/// effect sign-in has: putting the session where the rest of the app can
/// find it.
///
/// It holds no rule of its own. Whether a password is acceptable, how many
/// attempts are allowed and when an account stops being usable are the
/// backend's decisions, and a copy of any of them here would be a second
/// place to keep them in step.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._failureMapper, this._store);

  final AuthRemoteDataSource _remote;
  final FailureMapper _failureMapper;
  final AuthSessionStore _store;

  @override
  Future<Result<AuthSession>> signIn(PharmacistCredentials credentials) async {
    try {
      final session = await _remote.signIn(credentials);

      // Stored here, and only here, because this is the one place that knows
      // the sign-in succeeded *and* is allowed to touch storage. Before this
      // existed the session was returned to the screen and dropped: the app
      // showed a signed-in pharmacist while `readAccessToken` still answered
      // null, so every authenticated request would have gone out without a
      // token and every refresh would have reported the session expired.
      //
      // Deliberately after the call returns and before the success is
      // reported, so no caller can ever see a success for a session that was
      // not kept.
      await _store.write(session);

      return Success<AuthSession>(session);
    } on Object catch (error) {
      // The one place an exception becomes a Failure.
      return FailureResult<AuthSession>(_failureMapper.map(error));
    }
  }

  @override
  Future<Result<void>> requestPasswordReset(String phone) async {
    try {
      await _remote.requestPasswordReset(phone);
      return const Success<void>(null);
    } on Object catch (error) {
      return FailureResult<void>(_failureMapper.map(error));
    }
  }
}
