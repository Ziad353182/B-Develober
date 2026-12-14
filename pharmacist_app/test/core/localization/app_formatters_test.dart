import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/localization/app_formatters.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';

void main() {
  // The app does this in its composition root; a test has no composition root.
  setUpAll(AppFormatters.ensureLocaleData);

  final arabic = AppFormatters.of(AppLocalizationConfig.arabic);
  final english = AppFormatters.of(AppLocalizationConfig.english);

  group('numbers', () {
    test('render in Western digits in Arabic too', () {
      // Deliberate: prices and quantities are written with Western digits in
      // Egyptian commercial contexts, and a figure copied out of the app has to
      // stay parseable.
      expect(arabic.decimal(1250), '1,250');
      expect(english.decimal(1250), '1,250');
      expect(arabic.decimal(1250), isNot(contains('١')));
    });

    test('money carries the symbol it is given', () {
      // The currency comes from the backend per price; the app does not assume
      // one.
      expect(arabic.money(99.5, currencySymbol: 'EGP'), contains('EGP'));
      expect(arabic.money(99.5, currencySymbol: 'EGP'), contains('99.50'));
    });

    test('amount renders two decimals with no symbol', () {
      expect(english.amount(1250), '1,250.00');
      expect(english.amount(0.5), '0.50');
    });

    test('percent takes a fraction', () {
      expect(english.percent(0.15), contains('15'));
      expect(english.percent(0.15), contains('%'));
    });
  });

  group('distance', () {
    test('uses metres below a kilometre', () {
      expect(
        english.distance(850, metreUnit: 'm', kilometreUnit: 'km'),
        '850 m',
      );
    });

    test('switches to kilometres at a kilometre', () {
      expect(
        english.distance(1500, metreUnit: 'm', kilometreUnit: 'km'),
        '1.5 km',
      );
      expect(
        english.distance(12000, metreUnit: 'm', kilometreUnit: 'km'),
        '12 km',
      );
    });
  });

  group('remaining', () {
    test('reads as hours and minutes above an hour', () {
      expect(english.remaining(const Duration(hours: 47, minutes: 5)), '47:05');
    });

    test('reads as minutes below an hour', () {
      expect(english.remaining(const Duration(minutes: 9)), '0:09');
    });

    test('a closed window reads as zero, not as a negative', () {
      expect(english.remaining(Duration.zero), '0');
      expect(english.remaining(const Duration(hours: -3)), '0');
    });
  });

  group('dates', () {
    test('follow the language', () {
      final date = DateTime(2026, 3, 17);

      // Arabic month names in Arabic, English in English — unlike the numbers.
      expect(arabic.longDate(date), isNot(english.longDate(date)));
      expect(english.longDate(date), contains('March'));
    });

    test('date and time are joined for an audit trail', () {
      final moment = DateTime(2026, 3, 17, 15, 45);

      expect(english.dateTime(moment), contains('•'));
      expect(english.dateTime(moment), contains('2026'));
    });
  });
}
