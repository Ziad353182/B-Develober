import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/auth_session.dart';
import '../entities/pharmacist_credentials.dart';
import '../repositories/auth_repository.dart';

/// Signs a pharmacist in with an email or phone number and a password.
class SignInPharmacist implements UseCase<AuthSession, PharmacistCredentials> {
  const SignInPharmacist(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call(PharmacistCredentials input) =>
      _repository.signIn(input);
}
