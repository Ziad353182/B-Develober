import 'dart:ui';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app_localization_config.dart';

/// Formats dates, numbers, money and distances for display.
///
/// Dates follow the user's language: an Arabic interface shows Arabic month
/// names, which is what the pharmacist expects to read.
///
/// Numbers deliberately do not. Every numeric formatter here is built with the
/// `en` locale, so a price, a quantity or a distance renders in Western digits
/// (`1,250.00`) in both languages. Arabic in Egypt is written with Western
/// digits in commercial contexts — invoices, price lists, pharmacy shelves —
/// and Arabic-Indic digits (`١٢٥٠`) on a price would read as foreign. It also
/// keeps a figure copied out of the app parseable by anything that receives it.
/// The counterpart is [StringExtensions.withWesternDigits], which converts the
/// other way for anything the pharmacist types.
class AppFormatters {
  const AppFormatters(this._locale);

  /// Builds formatters for [locale]. Rebuild on a language switch: `intl`
  /// resolves patterns when the formatter is constructed, not when it is used.
  factory AppFormatters.of(Locale locale) => AppFormatters(locale);

  final Locale _locale;

  /// Loads the date symbols for every supported language.
  ///
  /// `intl` ships its locale data separately and throws when a `DateFormat` is
  /// built for a language whose symbols have not been loaded. In a running app
  /// the localisation delegates do this as a side effect of loading a locale,
  /// which makes the dependency invisible — and makes a formatter used outside
  /// the widget tree (a test, a background task, a generated document) throw.
  /// Calling this once in the composition root removes the surprise.
  static Future<void> ensureLocaleData() async {
    for (final locale in AppLocalizationConfig.supportedLocales) {
      await initializeDateFormatting(locale.languageCode);
    }
  }

  /// The locale date patterns are resolved against.
  String get _dateLocale => _locale.languageCode;

  /// The locale every number pattern is resolved against. Fixed on purpose;
  /// see the class comment.
  static const String _numberLocale = 'en';

  // Dates ----------------------------------------------------------------

  /// `12 Jan 2026`. The default for a date in a list or on a card.
  String date(DateTime value) =>
      DateFormat.yMMMd(_dateLocale).format(value.toLocal());

  /// `12 January 2026`. For a detail screen, where there is room.
  String longDate(DateTime value) =>
      DateFormat.yMMMMd(_dateLocale).format(value.toLocal());

  /// `3:45 PM`, or the 24 hour equivalent where the locale uses one.
  String time(DateTime value) =>
      DateFormat.jm(_dateLocale).format(value.toLocal());

  /// Date and time together, for an audit trail or an order's history.
  String dateTime(DateTime value) => '${date(value)} • ${time(value)}';

  /// `Monday`. For a delivery window or a working-hours row.
  String weekday(DateTime value) =>
      DateFormat.EEEE(_dateLocale).format(value.toLocal());

  /// A coarse "time left" for the objection window on a dispute.
  ///
  /// Rounded down to whole hours above an hour, and to whole minutes below it:
  /// a countdown to the second invites the pharmacist to watch it, and the
  /// deadline the backend enforces is the one that counts.
  String remaining(Duration value) {
    if (value <= Duration.zero) {
      return decimal(0);
    }
    if (value.inHours >= 1) {
      return '${decimal(value.inHours)}:'
          '${decimal(value.inMinutes.remainder(60)).padLeft(2, '0')}';
    }
    return '0:${decimal(value.inMinutes).padLeft(2, '0')}';
  }

  // Numbers ---------------------------------------------------------------

  /// A whole number with thousands separators: `1,250`.
  String decimal(num value) =>
      NumberFormat.decimalPattern(_numberLocale).format(value);

  /// A price. The currency symbol is passed in rather than assumed: the
  /// backend states the currency per price, and hard coding `EGP` here would
  /// be a business rule invented in the presentation layer.
  String money(num value, {required String currencySymbol}) =>
      NumberFormat.currency(
        locale: _numberLocale,
        symbol: currencySymbol,
        decimalDigits: 2,
      ).format(value);

  /// A price with no symbol, for a column that carries the currency in its
  /// header.
  String amount(num value) =>
      NumberFormat('#,##0.00', _numberLocale).format(value);

  /// `15%`. [value] is a fraction, so a 15 per cent discount is `0.15`.
  String percent(double value) => NumberFormat.decimalPercentPattern(
    locale: _numberLocale,
    decimalDigits: 0,
  ).format(value);

  /// A distance, switching to kilometres once metres stop being useful.
  ///
  /// The unit word is passed in because it has to be translated; this method
  /// decides the magnitude and the precision, not the wording.
  String distance(
    double metres, {
    required String metreUnit,
    required String kilometreUnit,
  }) {
    if (metres < 1000) {
      return '${decimal(metres.round())} $metreUnit';
    }
    final kilometres = metres / 1000;
    return '${NumberFormat('#,##0.#', _numberLocale).format(kilometres)}'
        ' $kilometreUnit';
  }
}
