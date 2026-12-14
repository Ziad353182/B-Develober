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
