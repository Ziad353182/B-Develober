import '../../../../core/result/result.dart';
import '../../../../core/usecase/use_case.dart';
import '../repositories/auth_repository.dart';

/// Asks the platform to start password recovery for a phone number.
///
/// Returns nothing on success on purpose. **What recovery actually does is a
/// backend decision that has not been made**: `INTEGRATIONS.md` records
/// "SMS or OTP — Unknown — Not confirmed" as of 2026-12-15. A code, a link, a
/// call from the administration — each would return something different, and
/// a shape invented here would have to be unpicked later.
///
/// So this use case carries exactly what is known: a pharmacist asked, for
/// this number, and the ask either reached the platform or it did not.
class RequestPasswordReset implements UseCase<void, String> {
  const RequestPasswordReset(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<void>> call(String phone) =>
      _repository.requestPasswordReset(phone);
}
