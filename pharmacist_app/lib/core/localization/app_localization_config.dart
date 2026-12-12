import 'dart:ui';

/// The languages the application ships with.
///
/// Arabic is first because it is the primary language of the platform, which
/// also makes it the fallback when the device locale is not supported.
abstract final class AppLocalizationConfig {
  static const Locale arabic = Locale('ar');
  static const Locale english = Locale('en');

  static const List<Locale> supportedLocales = <Locale>[arabic, english];

  static const Locale fallbackLocale = arabic;

  /// Picks the supported locale closest to the device setting.
  ///
  /// Matching on the language code alone means `ar-EG` and `ar-SA` both
  /// resolve to Arabic rather than falling back.
  static Locale resolve(Locale? deviceLocale, Iterable<Locale> supported) {
    if (deviceLocale == null) {
      return fallbackLocale;
    }
    for (final locale in supported) {
      if (locale.languageCode == deviceLocale.languageCode) {
        return locale;
      }
    }
    return fallbackLocale;
  }
}
