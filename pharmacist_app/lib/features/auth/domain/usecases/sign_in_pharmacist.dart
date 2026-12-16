import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../entities/login_outcome.dart';
import '../entities/pharmacist_credentials.dart';
import '../repositories/auth_repository.dart';

/// Signs a pharmacist in with a phone number and a password.
class SignInPharmacist implements UseCase<LoginOutcome, PharmacistCredentials> {
  const SignInPharmacist(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<LoginOutcome>> call(PharmacistCredentials input) =>
      _repository.signIn(input);
}
