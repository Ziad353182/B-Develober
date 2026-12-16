import 'package:json_annotation/json_annotation.dart';

part 'auth_api_models.g.dart';

/// Request and response models for the three `/api/auth/*` endpoints.
///
/// Every field here is taken from *Pharmacy Warehouse Platform — Login and
/// Registration API Contracts v1.0* (14 December 2026), sections 2 and 3.
/// Nothing is added: a field this file does not declare is a field the
/// contract does not define.
///
/// The backend is ASP.NET Core, so the wire format is camelCase and the
/// generated converters need no key overrides.
///
/// **These endpoints are specified but not built.** Section 10, point 1 of
/// the contract records that the backend project still contains only
/// `WeatherForecastController`, and point 4 records that no JWT service or
/// authentication setup exists yet. The models are therefore written against
/// the contract, not verified against a server.

/// `POST /api/auth/login` — section 3.1.2.
///
/// One field takes either an email or a phone number: the backend looks the
/// user up by email first and falls back to the phone number (section 3.1.6).
@JsonSerializable(createFactory: false)
class LoginRequestDto {
  const LoginRequestDto({required this.emailOrPhone, required this.password});

  Map<String, dynamic> toJson() => _$LoginRequestDtoToJson(this);

  /// Required. An email address or a phone number.
  final String emailOrPhone;

  /// Required, at least 8 characters (section 11).
  final String password;
}

/// `POST /api/auth/refresh` — section 3.2.1.
@JsonSerializable(createFactory: false)
class RefreshTokenRequestDto {
  const RefreshTokenRequestDto({required this.refreshToken});

  Map<String, dynamic> toJson() => _$RefreshTokenRequestDtoToJson(this);

  final String refreshToken;
}

/// `POST /api/auth/logout` — section 3.3.1.
///
/// The contract's own note says taking the identity from the JWT would be
/// better than trusting a `userId` in the body, and that a future version
/// should carry the refresh token so the server can revoke it. Until that
/// lands this is what the endpoint accepts.
@JsonSerializable(createFactory: false)
class LogoutRequestDto {
  const LogoutRequestDto({required this.userId});

  Map<String, dynamic> toJson() => _$LogoutRequestDtoToJson(this);

  final String userId;
}

/// 200 response of both login and refresh — sections 3.1.4 and 3.2.3.
@JsonSerializable(createToJson: false)
class LoginResponseDto {
  const LoginResponseDto({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAtUtc,
    required this.user,
    required this.permissions,
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseDtoFromJson(json);

  final String accessToken;
  final String refreshToken;

  /// ISO 8601 UTC, per the general rules in section 1.1.
  final DateTime accessTokenExpiresAtUtc;
  final ResponseUserDto user;

  /// Permission strings such as `patient.profile.read`. The contract gives
  /// the shape but not the catalogue of values, so nothing branches on them
  /// yet.
  @JsonKey(defaultValue: <String>[])
  final List<String> permissions;
}

/// Section 2.3.
@JsonSerializable(createToJson: false)
class ResponseUserDto {
  const ResponseUserDto({
    required this.id,
    required this.userName,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.accountType,
    required this.isActive,
    required this.createdAt,
    this.email,
    this.updatedAt,
  });

  factory ResponseUserDto.fromJson(Map<String, dynamic> json) =>
      _$ResponseUserDtoFromJson(json);

  final String id;
  final String userName;
  final String firstName;
  final String lastName;
  final String phoneNumber;

  /// Nullable in the DTO even though registration now requires an email:
  /// section 10, point 5 records that the `NOT NULL` migration has not run,
  /// so older rows can still come back without one.
  final String? email;

  /// 1 patient, 2 pharmacy, 3 warehouse, 4 admin (section 2.3).
  final int accountType;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;
}
