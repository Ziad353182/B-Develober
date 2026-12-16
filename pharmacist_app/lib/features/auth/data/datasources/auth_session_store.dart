import 'dart:convert';

import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/auth_session.dart';

/// Keeps the signed-in session in the device's secure store.
///
/// Tokens go to the iOS Keychain and the Android encrypted store, never to
/// `SharedPreferences` and never to a plain file: a refresh token in the
/// clear is a standing session for anyone who can read a backup.
///
/// The whole session is written under one key as JSON rather than one key per
/// field. Two reasons: a partially written session is unusable, and reading
/// four keys to answer "am I signed in" costs four Keychain round trips on
/// every app start.
class AuthSessionStore {
  const AuthSessionStore(this._storage);

  static const String _key = 'auth.session';

  final SecureStorageService _storage;

  /// The stored session, or null when signed out or when what is stored
  /// cannot be read back.
  ///
  /// A corrupt entry returns null instead of throwing. The only sensible
  /// response to an unreadable session is to sign in again, and a crash on
  /// launch is a worse way to say that.
  Future<AuthSession?> read() async {
    final raw = await _storage.read(_key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return _fromJson(json);
    } on Object {
      await _storage.delete(_key);
      return null;
    }
  }

  Future<void> write(AuthSession session) =>
      _storage.write(_key, jsonEncode(_toJson(session)));

  Future<void> clear() => _storage.delete(_key);

  Map<String, dynamic> _toJson(AuthSession s) => <String, dynamic>{
    'accessToken': s.accessToken,
    'refreshToken': s.refreshToken,
    'accessTokenExpiresAtUtc': s.accessTokenExpiresAtUtc
        .toUtc()
        .toIso8601String(),
    'permissions': s.permissions,
    'user': <String, dynamic>{
      'id': s.user.id,
      'userName': s.user.userName,
      'firstName': s.user.firstName,
      'lastName': s.user.lastName,
      'phoneNumber': s.user.phoneNumber,
      'email': s.user.email,
      'accountType': s.user.accountType?.wireValue,
      'isActive': s.user.isActive,
    },
  };

  AuthSession _fromJson(Map<String, dynamic> json) {
    final user = json['user']! as Map<String, dynamic>;
    final accountType = user['accountType'] as int?;

    return AuthSession(
      accessToken: json['accessToken']! as String,
      refreshToken: json['refreshToken']! as String,
      accessTokenExpiresAtUtc: DateTime.parse(
        json['accessTokenExpiresAtUtc']! as String,
      ),
      permissions: (json['permissions'] as List<dynamic>? ?? <dynamic>[])
          .cast<String>(),
      user: AuthenticatedUser(
        id: user['id']! as String,
        userName: user['userName']! as String,
        firstName: user['firstName']! as String,
        lastName: user['lastName']! as String,
        phoneNumber: user['phoneNumber']! as String,
        email: user['email'] as String?,
        accountType: accountType == null
            ? null
            : AccountType.fromWire(accountType),
        isActive: user['isActive']! as bool,
      ),
    );
  }
}
