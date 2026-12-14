import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Error vocabulary shared by every layer above the repositories.
///
/// A sealed union keeps the handling exhaustive: adding a case forces each
/// `switch` over a [Failure] to be revisited at compile time.
///
/// Three fields recur and mean three different things. [ServerFailure.errorCode]
/// and its siblings carry the backend's machine readable `error_code`, which is
/// what a screen branches on. `serverMessage` carries the backend's own
/// localised sentence, which is what the user reads when there is one —
/// the backend knows why a specific order was refused and the app does not.
/// `debugMessage` is for the log and never reaches a screen.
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
    String? serverMessage,
    String? debugMessage,
  }) = ServerFailure;

  /// The session expired or is no longer valid; the user must sign in again.
  const factory Failure.unauthorized({
    String? errorCode,
    String? serverMessage,
    String? debugMessage,
  }) = UnauthorizedFailure;

  /// The account is authenticated but not permitted to perform the action.
  const factory Failure.forbidden({
    String? errorCode,
    String? serverMessage,
    String? debugMessage,
  }) = ForbiddenFailure;

  /// The payload was rejected, with one entry per invalid field.
  const factory Failure.validation({
    @Default(<String, List<String>>{}) Map<String, List<String>> fieldErrors,
    String? errorCode,
    String? serverMessage,
    String? debugMessage,
  }) = ValidationFailure;

  /// Local storage could not be read or written.
  const factory Failure.cache({String? debugMessage}) = CacheFailure;

  /// The caller abandoned the request: a screen was closed, or a search was
  /// superseded by the next keystroke. A case of its own because it must never
  /// be reported to the user as an error.
  const factory Failure.cancelled({String? debugMessage}) = CancelledFailure;

  /// Fallback for errors that could not be classified.
  const factory Failure.unexpected({String? debugMessage}) = UnexpectedFailure;
}

/// The fields that only some cases carry, read without a `switch`.
///
/// Branching on an error code should not require matching five cases just to
/// find out that four of them have no code. Everything here is derived; none of
/// it is state.
extension FailureDetails on Failure {
  /// The backend's machine readable code, when the case carries one.
  String? get errorCode => switch (this) {
    ServerFailure(:final errorCode) => errorCode,
    UnauthorizedFailure(:final errorCode) => errorCode,
    ForbiddenFailure(:final errorCode) => errorCode,
    ValidationFailure(:final errorCode) => errorCode,
    NetworkFailure() ||
    TimeoutFailure() ||
    CacheFailure() ||
    CancelledFailure() ||
    UnexpectedFailure() => null,
  };

  /// The backend's own localised message, when it sent one.
  ///
  /// Empty strings are normalised to `null` so a caller only has to check for
  /// absence one way.
  String? get serverMessage {
    final message = switch (this) {
      ServerFailure(:final serverMessage) => serverMessage,
      UnauthorizedFailure(:final serverMessage) => serverMessage,
      ForbiddenFailure(:final serverMessage) => serverMessage,
      ValidationFailure(:final serverMessage) => serverMessage,
      NetworkFailure() ||
      TimeoutFailure() ||
      CacheFailure() ||
      CancelledFailure() ||
      UnexpectedFailure() => null,
    };
    if (message == null || message.trim().isEmpty) {
      return null;
    }
    return message;
  }

  /// Whether offering the user a retry makes sense.
  ///
  /// A connection problem or a 5xx may succeed on a second attempt. A rejected
  /// payload or an expired session will not, and a retry button on those
  /// teaches the pharmacist that the button does nothing.
  bool get isRetryable => switch (this) {
    NetworkFailure() || TimeoutFailure() => true,
    ServerFailure(:final statusCode) => statusCode == null || statusCode >= 500,
    UnauthorizedFailure() ||
    ForbiddenFailure() ||
    ValidationFailure() ||
    CacheFailure() ||
    CancelledFailure() => false,
    UnexpectedFailure() => true,
  };

  /// Whether the user abandoned the request themselves.
  bool get isCancellation => this is CancelledFailure;
}
