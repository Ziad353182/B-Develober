import 'dart:async';

import '../logging/app_logger.dart';

/// Outcome of an attempt to renew the session.
enum TokenRefreshOutcome {
  /// A new access token was obtained and stored. Replay the request.
  renewed,

  /// The refresh token is no longer valid. The user must sign in again.
  sessionExpired,

  /// The refresh could not be attempted — no connection, or the endpoint
  /// failed for a reason unrelated to the credentials. Distinct from
  /// [sessionExpired] because it must **not** sign the user out: a pharmacist
  /// losing their session every time the Wi-Fi drops would be unusable.
  failed,
}

/// Renews the session.
///
/// Implemented by the authentication feature, which owns the refresh token
/// and knows the endpoint. The endpoint is deliberately absent here: it is
/// `POST /api/auth/refresh` (API contract, section 3.2), and naming it in the
/// networking layer would tie the HTTP stack to one feature's routes.
abstract interface class TokenRefresher {
  /// Exchanges the stored refresh token for a new access token and stores it.
  Future<TokenRefreshOutcome> refresh();
}

/// Serialises concurrent refreshes so a session is renewed once.
///
/// This exists because of a specific failure. A screen opens and fires three
/// requests; the access token has just expired; all three come back 401. Without
/// coordination each one starts its own refresh. The second and third present a
/// refresh token the first has already consumed, the backend rejects them as
/// replayed, and the app signs the pharmacist out in the middle of their work —
/// a bug that only appears on a screen that loads more than one thing at once,
/// which is every screen.
///
/// With the coordinator the first caller performs the refresh and the other two
/// await the same future, then all three replay with the new token.
class TokenRefreshCoordinator {
  TokenRefreshCoordinator(this._refresher, this._logger);

  final TokenRefresher _refresher;
  final AppLogger _logger;

  /// The refresh currently running, if any. The whole mechanism.
  Future<TokenRefreshOutcome>? _inFlight;

  /// Whether a refresh is running right now.
  bool get isRefreshing => _inFlight != null;

  /// Refreshes, or joins the refresh already under way.
  Future<TokenRefreshOutcome> refresh() {
    final existing = _inFlight;
    if (existing != null) {
      return existing;
    }

    final future = _run();
    _inFlight = future;
    return future;
  }

  Future<TokenRefreshOutcome> _run() async {
    try {
      return await _refresher.refresh();
    } on Object catch (error, stackTrace) {
      // A thrown refresh is a failure, not an expiry: the token may still be
      // good and the network may simply be down.
      _logger.error(
        'Token refresh threw',
        error: error,
        stackTrace: stackTrace,
      );
      return TokenRefreshOutcome.failed;
    } finally {
      // Cleared in `finally` so a thrown refresh does not wedge every later
      // caller onto a future that will never complete again.
      _inFlight = null;
    }
  }
}

/// The [TokenRefresher] used until the authentication feature supplies one.
///
/// It reports [TokenRefreshOutcome.failed] rather than `sessionExpired`: with
/// no refresh wired up, a 401 means the app has no way to renew, not that the
/// user's session was revoked, and signing them out on that basis would be a
/// guess. Replace it in the composition root once the auth feature exists.
class UnavailableTokenRefresher implements TokenRefresher {
  const UnavailableTokenRefresher();

  @override
  Future<TokenRefreshOutcome> refresh() async => TokenRefreshOutcome.failed;
}
