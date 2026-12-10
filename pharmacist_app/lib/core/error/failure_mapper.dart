import 'app_exception.dart';
import 'failure.dart';

/// Translates an [AppException] from the data layer into a [Failure].
///
/// Repositories call this so the presentation layer never sees an exception
/// type, and every error reaching the UI is one of the known cases.
class FailureMapper {
  const FailureMapper();

  Failure map(Object error) {
    if (error is! AppException) {
      return Failure.unexpected(debugMessage: error.toString());
    }

    return switch (error) {
      NetworkException() => Failure.network(debugMessage: error.message),
      TimeoutException() => Failure.timeout(debugMessage: error.message),
      UnauthorizedException() => Failure.unauthorized(
        debugMessage: error.message,
      ),
      ForbiddenException() => Failure.forbidden(debugMessage: error.message),
      ValidationException() => Failure.validation(
        fieldErrors: error.fieldErrors,
        debugMessage: error.message,
      ),
      ServerException() => Failure.server(
        statusCode: error.statusCode,
        errorCode: error.errorCode,
        debugMessage: error.message,
      ),
      CacheException() => Failure.cache(debugMessage: error.message),
      UnexpectedException() => Failure.unexpected(debugMessage: error.message),
    };
  }
}
