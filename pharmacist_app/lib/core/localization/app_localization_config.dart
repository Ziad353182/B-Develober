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

  /// Language codes written right to left.
  ///
  /// A set rather than a check against [arabic] so adding Urdu or Kurdish later
  /// is one entry here instead of a condition in every layout.
  static const Set<String> rightToLeftLanguageCodes = <String>{
    'ar',
    'fa',
    'he',
    'ur',
  };

  /// Whether the app has strings for [locale], matched on language alone.
  static bool isSupported(Locale locale) => supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  /// Whether [locale] lays out right to left.
  ///
  /// Asked by code that has a locale but no `BuildContext` — a formatter, a
  /// header for a generated document — so it cannot go through `Directionality`.
  static bool isRightToLeft(Locale locale) =>
      rightToLeftLanguageCodes.contains(locale.languageCode);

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
