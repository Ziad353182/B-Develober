import '../../l10n/generated/app_localizations.dart';
import 'failure.dart';

/// Turns a [Failure] into a message the user can act on.
///
/// The backend's own message wins when there is one. It is already localised,
/// and it is specific — "this order was already dispatched" instead of "the
/// server rejected the request" — so discarding it in favour of a bundled
/// string throws away the only sentence that tells the pharmacist what to do.
/// The bundled strings are the fallback for the cases the backend cannot
/// describe: no connection, a timeout, a crash with no body at all.
///
/// Keeping the choice here means no widget decides what an error reads like.
class FailureMessageResolver {
  const FailureMessageResolver();

  String resolve(Failure failure, AppLocalizations localizations) =>
      failure.serverMessage ?? fallback(failure, localizations);

  /// The bundled string for [failure], ignoring anything the backend sent.
  ///
  /// Exposed for the rare screen that must show its own wording for a known
  /// `error_code` and still needs a default for the rest.
  String fallback(Failure failure, AppLocalizations localizations) =>
      switch (failure) {
        NetworkFailure() => localizations.errorNetwork,
        TimeoutFailure() => localizations.errorTimeout,
        ServerFailure() => localizations.errorServer,
        UnauthorizedFailure() => localizations.errorUnauthorized,
        ForbiddenFailure() => localizations.errorForbidden,
        ValidationFailure() => localizations.errorValidation,
        CacheFailure() => localizations.errorStorage,
        CancelledFailure() => localizations.errorUnexpected,
        UnexpectedFailure() => localizations.errorUnexpected,
      };
}
