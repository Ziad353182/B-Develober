import 'package:dio/dio.dart';

import '../error/app_exception.dart';
import 'models/api_error_response.dart';

/// Converts transport level errors into the application's exception types.
///
/// Keeping the translation in one place means no feature has to know what a
/// [DioException] is.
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
      DioExceptionType.cancel => UnexpectedException(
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
  AppException _mapResponse(DioException exception) {
    final response = exception.response;
    final statusCode = response?.statusCode;
    final error = _parseBody(response);
    final message = error?.message ?? 'The server rejected the request.';

    return switch (statusCode) {
      401 => UnauthorizedException(message, cause: exception),
      403 => ForbiddenException(message, cause: exception),
      422 => ValidationException(
        message,
        fieldErrors: error?.errors ?? const <String, List<String>>{},
        cause: exception,
      ),
      _ => ServerException(
        message,
        statusCode: statusCode,
        errorCode: error?.code,
        cause: exception,
      ),
    };
  }

  /// Reads the error envelope, tolerating a body that does not follow it.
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
