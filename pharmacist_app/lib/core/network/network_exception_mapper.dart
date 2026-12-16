import 'package:dio/dio.dart';

import '../error/app_exception.dart';
import 'models/api_error_response.dart';

/// Converts transport level errors into the application's exception types.
///
/// Keeping the translation in one place means no feature has to know what a
/// [DioException] is, and that the backend's `error_code` and localised message
/// are carried across on every path rather than on the ones somebody
/// remembered.
class NetworkExceptionMapper {
  const NetworkExceptionMapper();

  AppException map(DioException exception) {
    final stackTrace = exception.stackTrace;

    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => TimeoutException(
        'The request timed out.',
        cause: exception,
        stackTrace: stackTrace,
      ),
      DioExceptionType.connectionError => NetworkException(
        'No connection to the server.',
        cause: exception,
        stackTrace: stackTrace,
      ),
      // A cancellation is the user closing a screen or typing the next letter
      // of a search. Its own type, so nothing reports it as an error.
      DioExceptionType.cancel => CancelledException(
        'The request was cancelled.',
        cause: exception,
        stackTrace: stackTrace,
      ),
      DioExceptionType.badCertificate => NetworkException(
        'The server certificate was rejected.',
        cause: exception,
        stackTrace: stackTrace,
      ),
      DioExceptionType.badResponse => _mapResponse(exception),
      DioExceptionType.unknown => UnexpectedException(
        exception.message ?? 'An unexpected network error occurred.',
        cause: exception,
        stackTrace: stackTrace,
      ),
    };
  }

  /// Classifies an error response by its status code.
  ///
  /// 400 and 422 both mean the payload was rejected: a backend may use either
  /// for a failed field validation, and a screen that highlights the offending
  /// fields should not have to handle two cases to find out which one it got.
  ///
  /// A 409 that carries per-field messages joins them. The API contract's own
  /// conflict example (section 8.1) is a duplicate email or phone number, and
  /// it answers with the same `errors` map as a 400:
  ///
  /// ```json
  /// { "status": 409, "message": "Email or phone number is already
  ///   registered.", "errors": { "email": ["Email is already in use."] } }
  /// ```
  ///
  /// Left as a `ServerException` those messages are unreachable — that type
  /// has no `fieldErrors` — so a pharmacist registering with an address they
  /// already used would be shown a generic server error instead of a line
  /// under the field they have to change. For the screen's purposes a
  /// conflict *is* a validation failure: mark the fields, offer no retry.
  ///
  /// A 409 with no `errors` map stays a `ServerException`, because then there
  /// is nothing for a field to show and the conflict is about something the
  /// form does not have an input for.
  AppException _mapResponse(DioException exception) {
    final response = exception.response;
    final statusCode = response?.statusCode;
    final error = _parseBody(response);
    final message = error?.message;
    final debugMessage = message ?? 'The server rejected the request.';

    return switch (statusCode) {
      401 => UnauthorizedException(
        debugMessage,
        errorCode: error?.errorCode,
        serverMessage: message,
        cause: exception,
      ),
      403 => ForbiddenException(
        debugMessage,
        errorCode: error?.errorCode,
        serverMessage: message,
        cause: exception,
      ),
      409 when (error?.errors?.isNotEmpty ?? false) => ValidationException(
        debugMessage,
        fieldErrors: error!.errors!,
        errorCode: error.errorCode,
        serverMessage: message,
        cause: exception,
      ),
      400 || 422 => ValidationException(
        debugMessage,
        fieldErrors: error?.errors ?? const <String, List<String>>{},
        errorCode: error?.errorCode,
        serverMessage: message,
        cause: exception,
      ),
      _ => ServerException(
        debugMessage,
        statusCode: statusCode,
        errorCode: error?.errorCode,
        serverMessage: message,
        cause: exception,
      ),
    };
  }

  /// Reads the error envelope, tolerating a body that does not follow it.
  ///
  /// A 502 from a proxy is an HTML page, and a crashed backend may send
  /// nothing at all; neither should turn into a parse error on top of the
  /// error the user already has.
  ApiErrorResponse? _parseBody(Response<dynamic>? response) {
    final data = response?.data;
    if (data is! Map<String, dynamic>) {
      return null;
    }
    try {
      return ApiErrorResponse.fromJson(data);
    } on Object {
      return null;
    }
  }
}
