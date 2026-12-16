import 'app_exception.dart';
import 'failure.dart';

/// Translates an [AppException] from the data layer into a [Failure].
///
/// Repositories call this so the presentation layer never sees an exception
/// type, and every error reaching the UI is one of the known cases. The
/// backend's `error_code` and localised message are carried across rather than
/// dropped: losing them here is what forces a screen to show a generic
/// "something went wrong" for an error the backend described precisely.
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
        errorCode: error.errorCode,
        serverMessage: error.serverMessage,
        debugMessage: error.message,
      ),
      ForbiddenException() => Failure.forbidden(
        errorCode: error.errorCode,
        serverMessage: error.serverMessage,
        debugMessage: error.message,
      ),
      ValidationException() => Failure.validation(
        fieldErrors: error.fieldErrors,
        errorCode: error.errorCode,
        serverMessage: error.serverMessage,
        debugMessage: error.message,
      ),
      ServerException() => Failure.server(
        statusCode: error.statusCode,
        errorCode: error.errorCode,
        serverMessage: error.serverMessage,
        debugMessage: error.message,
      ),
      CacheException() => Failure.cache(debugMessage: error.message),
      CancelledException() => Failure.cancelled(debugMessage: error.message),
      UnexpectedException() => Failure.unexpected(debugMessage: error.message),
    };
  }
}
