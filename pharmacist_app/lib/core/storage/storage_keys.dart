/// Every key used in device storage, declared once.
///
/// Centralising them prevents the silent data loss that follows a typo in a
/// string literal repeated across features.
abstract final class StorageKeys {
  /// Secure storage: session credentials.
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';

  /// Preferences: non sensitive user choices.
  static const String localeCode = 'locale_code';
  static const String themeMode = 'theme_mode';
  static const String onboardingCompleted = 'onboarding_completed';
}
