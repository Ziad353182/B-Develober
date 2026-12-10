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

/// Placeholder used until the authentication feature is implemented.
///
/// It reports a signed out session, which keeps the networking layer usable
/// and keeps the composition root honest about what is not wired yet.
class UnauthenticatedTokenProvider implements AuthTokenProvider {
  const UnauthenticatedTokenProvider();

  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<void> onSessionExpired() async {}
}
