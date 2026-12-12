import '../../l10n/generated/app_localizations.dart';
import 'failure.dart';

/// Turns a [Failure] into a message the user can act on.
///
/// Keeping the mapping here means no widget decides what an error reads
/// like, and every screen reports the same failure the same way.
class FailureMessageResolver {
  const FailureMessageResolver();

  String resolve(Failure failure, AppLocalizations localizations) =>
      switch (failure) {
        NetworkFailure() => localizations.errorNetwork,
        TimeoutFailure() => localizations.errorTimeout,
        ServerFailure() => localizations.errorServer,
        UnauthorizedFailure() => localizations.errorUnauthorized,
        ForbiddenFailure() => localizations.errorForbidden,
        ValidationFailure() => localizations.errorValidation,
        CacheFailure() => localizations.errorUnexpected,
        UnexpectedFailure() => localizations.errorUnexpected,
      };
}
