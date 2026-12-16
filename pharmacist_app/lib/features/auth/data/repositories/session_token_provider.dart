import '../../../../core/error/app_exception.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/auth_token_provider.dart';
import '../../../../core/network/token_refresh_coordinator.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/auth_session_store.dart';

/// Connects the stored session to the networking layer.
///
/// Implements both seams `core/network` declares, because they are two views
/// of one piece of state: the interceptor asks for the current access token,
/// and on a 401 asks for the session to be renewed. Splitting them across two
/// classes would mean two of them reading and writing the same store.
///
/// Nothing in `core/network` depends on this file; the composition root hands
/// it over, which is what keeps the HTTP layer free of the auth feature.
class SessionTokenProvider implements AuthTokenProvider, TokenRefresher {
  const SessionTokenProvider(this._store, this._remote, this._logger);

  final AuthSessionStore _store;
  final AuthRemoteDataSource _remote;
  final AppLogger _logger;

  @override
  Future<String?> readAccessToken() async => (await _store.read())?.accessToken;

  @override
  Future<void> onSessionExpired() => _store.clear();

  @override
  Future<TokenRefreshOutcome> refresh() async {
    final current = await _store.read();
    if (current == null) {
      return TokenRefreshOutcome.sessionExpired;
    }

    try {
      final renewed = await _remote.refreshSession(current.refreshToken);
      // The backend rotates the refresh token on every successful call
      // (contract, section 3.2.3), so the whole session is replaced rather
      // than the access token patched into the old one.
      await _store.write(renewed);
      return TokenRefreshOutcome.renewed;
    } on Object catch (error, stackTrace) {
      // The distinction that matters: a refused token means sign in again, a
      // dead connection does not. Treating the second as the first signs a
      // pharmacist out every time the Wi-Fi drops.
      final expired = _isRejection(error);
      _logger.warning(
        expired
            ? 'Refresh token rejected; signing out.'
            : 'Refresh could not be attempted; keeping the session.',
        error: error,
        stackTrace: stackTrace,
      );

      if (expired) {
        await _store.clear();
        return TokenRefreshOutcome.sessionExpired;
      }
      return TokenRefreshOutcome.failed;
    }
  }

  /// Whether the backend refused the refresh token itself.
  ///
  /// Only 401 says that. A 5xx, a timeout or no connection are all the
  /// server or the network failing, not the credential being wrong.
  bool _isRejection(Object error) => error is UnauthorizedException;
}
