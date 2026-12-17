import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Error vocabulary shared by every layer above the repositories.
///
/// A sealed union keeps the handling exhaustive: adding a case forces each
/// `switch` over a [Failure] to be revisited at compile time.
@freezed
sealed class Failure with _$Failure {
  /// No usable connection, or the host could not be reached.
  const factory Failure.network({String? debugMessage}) = NetworkFailure;

  /// The request did not complete inside the configured timeout.
  const factory Failure.timeout({String? debugMessage}) = TimeoutFailure;

  /// The backend answered with an error status code.
  const factory Failure.server({
    int? statusCode,
    String? errorCode,
    String? debugMessage,
  }) = ServerFailure;

  /// The session expired or is no longer valid; the user must sign in again.
  const factory Failure.unauthorized({String? debugMessage}) =
      UnauthorizedFailure;

  /// The account is authenticated but not permitted to perform the action.
  const factory Failure.forbidden({String? debugMessage}) = ForbiddenFailure;

  /// The payload was rejected, with one entry per invalid field.
  const factory Failure.validation({
    @Default(<String, List<String>>{}) Map<String, List<String>> fieldErrors,
    String? debugMessage,
  }) = ValidationFailure;

  /// Local storage could not be read or written.
  const factory Failure.cache({String? debugMessage}) = CacheFailure;

  /// Fallback for errors that could not be classified.
  const factory Failure.unexpected({String? debugMessage}) = UnexpectedFailure;
}

/// The fields that only some cases carry, read without a `switch`.
extension FailureDetails on Failure {
  /// Whether offering the user a retry makes sense.
  ///
  /// A connection problem or a 5xx may succeed on a second attempt. A rejected
  /// payload or an expired session will not.
  bool get isRetryable => switch (this) {
    NetworkFailure() || TimeoutFailure() => true,
    ServerFailure(:final statusCode) => statusCode == null || statusCode >= 500,
    UnauthorizedFailure() ||
    ForbiddenFailure() ||
    ValidationFailure() ||
    CacheFailure() => false,
    UnexpectedFailure() => true,
  };
}
