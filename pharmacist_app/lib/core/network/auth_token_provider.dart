/// Supplies the credentials the networking layer attaches to each request.
///
/// Declared here so the HTTP layer never depends on the authentication
/// feature; the feature provides the implementation.
abstract interface class AuthTokenProvider {
  /// Token for the `Authorization` header, or `null` when signed out.
  Future<String?> readAccessToken();

  /// Invoked once the backend rejects the session, so the app can sign out.
  Future<void> onSessionExpired();
}

/// Reports a permanently signed-out session.
///
/// The authentication feature now supplies the real implementation
/// (`SessionTokenProvider`), which the composition root adapts in. This
/// remains for a build that deliberately has no authentication — a test that
/// wants every request to go out unauthenticated, for instance.
class UnauthenticatedTokenProvider implements AuthTokenProvider {
  const UnauthenticatedTokenProvider();

  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<void> onSessionExpired() async {}
}
