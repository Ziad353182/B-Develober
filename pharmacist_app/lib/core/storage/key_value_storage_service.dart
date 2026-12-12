import 'package:shared_preferences/shared_preferences.dart';

import '../error/app_exception.dart';

/// Storage for non sensitive preferences such as the chosen language.
///
/// Nothing confidential belongs here; session data goes to secure storage.
abstract interface class KeyValueStorageService {
  String? readString(String key);
  Future<void> writeString(String key, String value);
  bool? readBool(String key);
  Future<void> writeBool(String key, {required bool value});
  Future<void> remove(String key);
}

class SharedPreferencesStorageService implements KeyValueStorageService {
  const SharedPreferencesStorageService(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? readString(String key) => _preferences.getString(key);

  @override
  Future<void> writeString(String key, String value) =>
      _guard(() => _preferences.setString(key, value), 'write "$key"');

  @override
  bool? readBool(String key) => _preferences.getBool(key);

  @override
  Future<void> writeBool(String key, {required bool value}) =>
      _guard(() => _preferences.setBool(key, value), 'write "$key"');

  @override
  Future<void> remove(String key) =>
      _guard(() => _preferences.remove(key), 'remove "$key"');

  Future<void> _guard(
    Future<bool> Function() action,
    String description,
  ) async {
    try {
      await action();
    } on Object catch (error, stackTrace) {
      throw CacheException(
        'Preferences failed to $description.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }
}
