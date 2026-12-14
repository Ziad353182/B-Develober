import 'package:dio/dio.dart';

import '../auth_token_provider.dart';
import '../token_refresh_coordinator.dart';

/// Attaches the bearer token, and renews the session once on a 401.
///
/// The sequence on a 401 is: ask the coordinator to refresh (which joins a
/// refresh already running rather than starting a second), and on success
/// replay the original request with the new token. On an expiry, tell the token
/// provider so the app signs out. On a failure that is not an expiry — no
/// connection, the refresh endpoint itself down — pass the 401 along without
/// signing anyone out.
///
/// Two guards keep this from looping. A replayed request is marked on
/// `options.extra`, so a second 401 on the replay is passed through instead of
/// triggering another refresh. And the refresh call itself is exempt: a 401 on
/// the refresh endpoint is the expiry, not something to refresh for.
class AuthInterceptor extends Interceptor {
  const AuthInterceptor(this._tokenProvider, this._coordinator, this._dio);

  final AuthTokenProvider _tokenProvider;
  final TokenRefreshCoordinator _coordinator;
  final Dio _dio;

  static const String _authorizationHeader = 'Authorization';

  /// Marks a request that has already been replayed after a refresh.
  static const String retriedKey = 'auth_retried';

  /// Set by the authentication feature on its own refresh call, so this
  /// interceptor leaves it alone.
  static const String skipKey = 'auth_skip';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipKey] == true) {
      handler.next(options);
      return;
    }

    final token = await _tokenProvider.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers[_authorizationHeader] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;

    final isUnauthorized = err.response?.statusCode == 401;
    final alreadyRetried = options.extra[retriedKey] == true;
    final isRefreshCall = options.extra[skipKey] == true;

    if (!isUnauthorized || alreadyRetried || isRefreshCall) {
      handler.next(err);
      return;
    }

    final outcome = await _coordinator.refresh();

    switch (outcome) {
      case TokenRefreshOutcome.renewed:
        options.extra[retriedKey] = true;
        try {
          // `fetch` re-runs the chain, so `onRequest` above attaches the new
          // token and the idempotency key on `extra` is carried across.
          final response = await _dio.fetch<dynamic>(options);
          handler.resolve(response);
        } on DioException catch (replayError) {
          handler.next(replayError);
        }
      case TokenRefreshOutcome.sessionExpired:
        await _tokenProvider.onSessionExpired();
        handler.next(err);
      case TokenRefreshOutcome.failed:
        handler.next(err);
    }
  }
}
