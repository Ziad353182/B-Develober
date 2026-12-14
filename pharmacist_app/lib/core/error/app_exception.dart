/// Exceptions raised by the data layer.
///
/// They never cross into the presentation layer: the repositories translate
/// them into a `Failure` so that the UI depends on one error vocabulary only.
///
/// [errorCode] and [serverMessage] mirror the fields on `Failure` so the
/// translation is a move, not a reconstruction: anything the backend told us
/// survives the trip to the screen.
sealed class AppException implements Exception {
  const AppException(
    this.message, {
    this.errorCode,
    this.serverMessage,
    this.cause,
    this.stackTrace,
  });

  /// Developer facing description. Goes to the log, never to a screen.
  final String message;

  /// The backend's machine readable `error_code`, when it sent one.
  final String? errorCode;

  /// The backend's own localised sentence, when it sent one. This is what the
  /// user should read, because it is specific in a way a bundled string is not.
  final String? serverMessage;

  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// The device could not reach the backend at all.
class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause, super.stackTrace});
}

/// The request exceeded the configured connect or receive timeout.
class TimeoutException extends AppException {
  const TimeoutException(super.message, {super.cause, super.stackTrace});
}

/// The backend answered with a non success status code.
class ServerException extends AppException {
  const ServerException(
    super.message, {
    required this.statusCode,
    super.errorCode,
    super.serverMessage,
    super.cause,
    super.stackTrace,
  });

  final int? statusCode;
}

/// The session is missing, expired or was revoked.
class UnauthorizedException extends AppException {
  const UnauthorizedException(
    super.message, {
    super.errorCode,
    super.serverMessage,
    super.cause,
    super.stackTrace,
  });
}

/// The account lacks the permission required by the requested operation.
class ForbiddenException extends AppException {
  const ForbiddenException(
    super.message, {
    super.errorCode,
    super.serverMessage,
    super.cause,
    super.stackTrace,
  });
}

/// The backend rejected the payload and returned per field messages.
class ValidationException extends AppException {
  const ValidationException(
    super.message, {
    this.fieldErrors = const <String, List<String>>{},
    super.errorCode,
    super.serverMessage,
    super.cause,
    super.stackTrace,
  });

  final Map<String, List<String>> fieldErrors;
}

/// Reading from or writing to device storage failed.
class CacheException extends AppException {
  const CacheException(super.message, {super.cause, super.stackTrace});
}

/// The caller abandoned the request before it finished.
class CancelledException extends AppException {
  const CancelledException(super.message, {super.cause, super.stackTrace});
}

/// Anything the layers above could not classify.
class UnexpectedException extends AppException {
  const UnexpectedException(super.message, {super.cause, super.stackTrace});
}
