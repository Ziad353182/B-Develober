import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../logging/app_logger.dart';
import 'auth_token_provider.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

/// Builds the single configured [Dio] instance used by the whole application.
class DioFactory {
  const DioFactory(this._config, this._logger, this._tokenProvider);

  final AppConfig _config;
  final AppLogger _logger;
  final AuthTokenProvider _tokenProvider;

  Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _config.apiBaseUrl,
        connectTimeout: _config.connectTimeout,
        receiveTimeout: _config.receiveTimeout,
        headers: const <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        // Status codes are classified by the error mapper, not by Dio.
        validateStatus: (status) => status != null && status < 400,
      ),
    );

    dio.interceptors.add(AuthInterceptor(_tokenProvider));
    if (_config.enableVerboseLogging) {
      dio.interceptors.add(LoggingInterceptor(_logger));
    }
    return dio;
  }
}
