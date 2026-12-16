import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/features/auth/data/models/auth_api_models.dart';
import 'package:pharmacist_app/features/auth/domain/entities/auth_session.dart';

/// The exact payload printed in section 3.1.5 of the API contract, copied
/// rather than paraphrased. If the backend changes shape, this is the test
/// that should fail first.
const String _loginResponse = '''
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "7c4c6a88-4e6c-4c2c-8ea1-6ecb8c2a4d1f",
  "accessTokenExpiresAtUtc": "2026-12-14T13:30:00Z",
  "user": {
    "id": "2bdc6a69-4c92-442b-9d14-c2a7db7f6f12",
    "userName": "ahmed",
    "firstName": "Ahmed",
    "lastName": "Ali",
    "phoneNumber": "01012345678",
    "email": "ahmed@example.com",
    "accountType": 1,
    "isActive": true,
    "createdAt": "2026-12-14T10:00:00Z",
    "updatedAt": null
  },
  "permissions": ["patient.profile.read"]
}
''';

void main() {
  group('LoginResponseDto', () {
    test("parses the contract's own 200 example", () {
      final dto = LoginResponseDto.fromJson(
        jsonDecode(_loginResponse) as Map<String, dynamic>,
      );

      expect(dto.refreshToken, '7c4c6a88-4e6c-4c2c-8ea1-6ecb8c2a4d1f');
      expect(
        dto.accessTokenExpiresAtUtc.toUtc(),
        DateTime.utc(2026, 12, 14, 13, 30),
      );
      expect(dto.permissions, <String>['patient.profile.read']);
      expect(dto.user.userName, 'ahmed');
      expect(dto.user.accountType, 1);
      expect(dto.user.isActive, isTrue);
      expect(dto.user.updatedAt, isNull);
    });

    test('a missing permissions list is empty, not a crash', () {
      final json = jsonDecode(_loginResponse) as Map<String, dynamic>
        ..remove('permissions');

      expect(LoginResponseDto.fromJson(json).permissions, isEmpty);
    });

    test('an account with no email still parses', () {
      // Section 10, point 5: the NOT NULL migration has not run, so rows
      // predating it can still come back without one.
      final json = jsonDecode(_loginResponse) as Map<String, dynamic>;
      (json['user']! as Map<String, dynamic>)['email'] = null;

      expect(LoginResponseDto.fromJson(json).user.email, isNull);
    });
  });

  group('request bodies', () {
    test('login sends exactly the two fields the DTO declares', () {
      const request = LoginRequestDto(
        emailOrPhone: '01012345678',
        password: 'Password123',
      );

      expect(request.toJson(), <String, dynamic>{
        'emailOrPhone': '01012345678',
        'password': 'Password123',
      });
    });

    test('refresh sends only the refresh token', () {
      const request = RefreshTokenRequestDto(refreshToken: 'r');

      expect(request.toJson(), <String, dynamic>{'refreshToken': 'r'});
    });

    test('logout sends only the user id', () {
      const request = LogoutRequestDto(userId: 'u');

      expect(request.toJson(), <String, dynamic>{'userId': 'u'});
    });
  });

  group('AccountType', () {
    test("maps the contract's numbers, which are not declaration order", () {
      expect(AccountType.fromWire(1), AccountType.patient);
      expect(AccountType.fromWire(2), AccountType.pharmacy);
      expect(AccountType.fromWire(3), AccountType.warehouse);
      expect(AccountType.fromWire(4), AccountType.admin);
    });

    test('an unknown value is null rather than a fallback', () {
      // Quietly treating a new type as `patient` would let the wrong person
      // into the pharmacist app.
      expect(AccountType.fromWire(99), isNull);
      expect(AccountType.fromWire(0), isNull);
    });
  });
}
