import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../error/app_exception.dart';

/// Storage for session tokens and anything else that must not be readable
/// from a backup or another application.
///
/// Backed by the iOS Keychain and the Android encrypted store, which
/// satisfies the requirement that session data is never kept in the clear.
abstract interface class SecureStorageService {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> clear();
}

class FlutterSecureStorageService implements SecureStorageService {
  const FlutterSecureStorageService(this._storage);

  /// Builds an instance restricted to this device, so the tokens are not
  /// carried to another phone by an encrypted backup.
  factory FlutterSecureStorageService.withDefaults() =>
      const FlutterSecureStorageService(
        FlutterSecureStorage(
          iOptions: IOSOptions(
            accessibility: KeychainAccessibility.first_unlock_this_device,
          ),
        ),
      );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) =>
      _guard(() => _storage.read(key: key), 'read "$key"');

  @override
  Future<void> write(String key, String value) =>
      _guard(() => _storage.write(key: key, value: value), 'write "$key"');

  @override
  Future<void> delete(String key) =>
      _guard(() => _storage.delete(key: key), 'delete "$key"');

  @override
  Future<void> clear() => _guard(_storage.deleteAll, 'clear secure storage');

  /// Wraps a platform call so callers see a [CacheException], not a
  /// platform specific error, and the original cause is preserved.
  Future<T> _guard<T>(Future<T> Function() action, String description) async {
    try {
      return await action();
    } on Object catch (error, stackTrace) {
      throw CacheException(
        'Secure storage failed to $description.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }
}
