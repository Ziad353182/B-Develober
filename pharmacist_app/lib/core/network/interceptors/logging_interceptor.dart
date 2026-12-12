import 'package:dio/dio.dart';

import '../../logging/app_logger.dart';

/// Traces HTTP traffic without ever printing credentials or payloads.
///
/// Request and response bodies carry prescriptions, patient details and
/// session tokens, so only method, path, status and duration are recorded.
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._logger);

  final AppLogger _logger;

  static const String _startedAtKey = 'started_at';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startedAtKey] = DateTime.now();
    _logger.debug('--> ${options.method} ${options.uri.path}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.debug(
      '<-- ${response.statusCode} ${response.requestOptions.uri.path}'
      ' (${_elapsedOf(response.requestOptions)})',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      '<-- ${err.type.name} ${err.requestOptions.uri.path}'
      ' (${_elapsedOf(err.requestOptions)})',
      error: err,
    );
    handler.next(err);
  }

  /// Formats how long the request has been in flight.
  String _elapsedOf(RequestOptions options) {
    final startedAt = options.extra[_startedAtKey];
    if (startedAt is! DateTime) {
      return 'unknown';
    }
    return '${DateTime.now().difference(startedAt).inMilliseconds}ms';
  }
}
