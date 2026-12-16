import '../../../../core/network/api_client.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/pharmacist_credentials.dart';
import '../models/auth_api_models.dart';
import 'auth_remote_data_source.dart';

/// The three `/api/auth/*` endpoints of the API contract v1.0.
///
/// Paths, request bodies and response shapes come from sections 3.1 to 3.3.
/// Error handling is deliberately absent: [ApiClient] already turns a failed
/// request into a typed `AppException`, and the repository above catches it.
///
/// **Not exercised against a server.** Section 10, point 1 of the contract
/// records that the backend still has only `WeatherForecastController`, and
/// point 4 that no JWT service or authentication setup exists. This class is
/// written to the contract and covered by tests that fake the transport; it
/// has never completed a real round trip, and the first run against a live
/// backend should be treated as the real integration test.
class RemoteAuthDataSource implements AuthRemoteDataSource {
  const RemoteAuthDataSource(this._client);

  /// Section 1.2, the endpoint map.
  static const String loginPath = '/api/auth/login';
  static const String refreshPath = '/api/auth/refresh';
  static const String logoutPath = '/api/auth/logout';

  final ApiClient _client;

  @override
  Future<AuthSession> signIn(PharmacistCredentials credentials) async {
    final body = await _client.post<Map<String, dynamic>>(
      loginPath,
      data: LoginRequestDto(
        emailOrPhone: credentials.emailOrPhone,
        password: credentials.password,
      ).toJson(),
    );

    return _sessionFrom(body);
  }

  @override
  Future<AuthSession> refreshSession(String refreshToken) async {
    final body = await _client.post<Map<String, dynamic>>(
      refreshPath,
      data: RefreshTokenRequestDto(refreshToken: refreshToken).toJson(),
    );

    return _sessionFrom(body);
  }

  @override
  Future<void> signOut(String userId) => _client.post<void>(
    logoutPath,
    data: LogoutRequestDto(userId: userId).toJson(),
  );

  /// Always throws: the contract defines no password-reset endpoint.
  ///
  /// A silent no-op would be worse than this. It would show the pharmacist a
  /// "request received" screen for a request that was never sent and that
  /// nobody will act on.
  @override
  Future<void> requestPasswordReset(String phone) => throw UnsupportedError(
    'The API contract v1.0 defines no password-reset endpoint. '
    'Section 1.2 lists login, refresh, logout and the four register '
    'paths, and none of them resets a password.',
  );

  AuthSession _sessionFrom(Map<String, dynamic> body) {
    final dto = LoginResponseDto.fromJson(body);

    return AuthSession(
      accessToken: dto.accessToken,
      refreshToken: dto.refreshToken,
      accessTokenExpiresAtUtc: dto.accessTokenExpiresAtUtc.toUtc(),
      permissions: dto.permissions,
      user: AuthenticatedUser(
        id: dto.user.id,
        userName: dto.user.userName,
        firstName: dto.user.firstName,
        lastName: dto.user.lastName,
        phoneNumber: dto.user.phoneNumber,
        email: dto.user.email,
        accountType: AccountType.fromWire(dto.user.accountType),
        isActive: dto.user.isActive,
      ),
    );
  }
}
