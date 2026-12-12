import 'package:dio/dio.dart';

import '../auth_token_provider.dart';

/// Attaches the bearer token to outgoing requests and reports expiry.
///
/// Refreshing the token is deliberately absent: the refresh contract is not
/// defined yet, and guessing one would have to be unpicked later.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenProvider);

  final AuthTokenProvider _tokenProvider;

  static const String _authorizationHeader = 'Authorization';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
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
    if (err.response?.statusCode == 401) {
      await _tokenProvider.onSessionExpired();
    }
    handler.next(err);
  }
}
