import 'package:dio/dio.dart';

import '../app_info/app_info.dart';
import '../config/app_config.dart';
import '../logging/app_logger.dart';
import 'auth_token_provider.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/client_info_interceptor.dart';
import 'interceptors/idempotency_interceptor.dart';
import 'interceptors/locale_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'token_refresh_coordinator.dart';

/// Builds the single configured [Dio] instance used by the whole application.
///
/// **The order of the interceptors is the behaviour**, so it is spelled out
/// rather than left to whoever adds the next one:
///
/// 1. [ClientInfoInterceptor] and [LocaleInterceptor] — headers that every
///    request carries, including a retry and a replay after a refresh. First,
///    so nothing can be sent without them.
/// 2. [IdempotencyInterceptor] — mints the key and stores it on
///    `options.extra`. **Before** the retry and auth interceptors, because both
///    of those re-enter with the same options and must find the same key there.
/// 3. [AuthInterceptor] — attaches the bearer on the way out; on a 401
///    refreshes once and replays. Before the retry interceptor so a 401 is
///    handled as an expiry rather than counted as a failed attempt.
/// 4. [RetryInterceptor] — repeats what a second attempt can fix.
/// 5. [LoggingInterceptor] — last, in development only, so what it records is
///    the request as it actually goes out.
class DioFactory {
  const DioFactory({
    required this._config,
    required this._logger,
    required this._tokenProvider,
    required this._refreshCoordinator,
    required this._appInfo,
    required this._languageTag,
  });

  final AppConfig _config;
  final AppLogger _logger;
  final AuthTokenProvider _tokenProvider;
  final TokenRefreshCoordinator _refreshCoordinator;
  final AppInfo _appInfo;
  final String Function() _languageTag;

  Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _config.apiBaseUrl,
        connectTimeout: _config.connectTimeout,
        receiveTimeout: _config.receiveTimeout,
        sendTimeout: _config.receiveTimeout,
        headers: const <String, String>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        // Status codes are classified by the error mapper, not by Dio.
        validateStatus: (status) => status != null && status < 400,
      ),
    );

    dio.interceptors.addAll(<Interceptor>[
      ClientInfoInterceptor(_appInfo),
      LocaleInterceptor(_languageTag),
      const IdempotencyInterceptor(),
      AuthInterceptor(_tokenProvider, _refreshCoordinator, dio),
      RetryInterceptor(dio: dio, logger: _logger),
      if (_config.enableVerboseLogging) LoggingInterceptor(_logger),
    ]);

    return dio;
  }
}
