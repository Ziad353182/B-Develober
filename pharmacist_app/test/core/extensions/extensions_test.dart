import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/extensions/date_time_extensions.dart';
import 'package:pharmacist_app/core/extensions/string_extensions.dart';

void main() {
  group('StringExtensions.withWesternDigits', () {
    test('converts Arabic-Indic digits', () {
      // Without this, a quantity typed on an Arabic keyboard parses to null.
      expect('٠١٢٣٤٥٦٧٨٩'.withWesternDigits, '0123456789');
      expect(int.tryParse('٥'.withWesternDigits), 5);
    });

    test('converts extended Arabic-Indic (Persian) digits', () {
      expect('۰۱۲۳۴۵۶۷۸۹'.withWesternDigits, '0123456789');
    });

    test('leaves Western digits and Arabic letters alone', () {
      expect('0123456789'.withWesternDigits, '0123456789');
      expect('صيدلية'.withWesternDigits, 'صيدلية');
    });

    test('converts digits mixed into text', () {
      expect('الكمية ٥ علب'.withWesternDigits, 'الكمية 5 علب');
    });

    test('an empty string is returned unchanged', () {
      expect(''.withWesternDigits, '');
    });
  });

  group('StringExtensions', () {
    test('isBlank treats whitespace as empty', () {
      expect(''.isBlank, isTrue);
      expect('   '.isBlank, isTrue);
      expect('\n\t'.isBlank, isTrue);
      expect(' x '.isBlank, isFalse);
      expect(' x '.isNotBlank, isTrue);
    });

    test('trimmedOrNull drops a value that is only whitespace', () {
      expect('  value  '.trimmedOrNull, 'value');
      expect('   '.trimmedOrNull, isNull);
    });

    test('truncate only shortens what is too long', () {
      expect('short'.truncate(10), 'short');
      expect('a long sentence'.truncate(6), 'a long…');
    });

    test('initials takes the first letter of the first two words', () {
      expect('Menna Elwan'.initials, 'ME');
      expect('صيدلية النور'.initials, 'صا');
      expect('Single'.initials, 'S');
      expect('   '.initials, '');
    });
  });

  group('DateTimeExtensions', () {
    test('startOfDay and endOfDay bracket the day', () {
      final moment = DateTime(2026, 3, 17, 14, 30, 15);

      expect(moment.startOfDay, DateTime(2026, 3, 17));
      expect(moment.endOfDay.hour, 23);
      expect(moment.endOfDay.day, 17);
    });

    test('isSameDayAs ignores the time', () {
      final morning = DateTime(2026, 3, 17, 8);
      final evening = DateTime(2026, 3, 17, 23, 59);
      final nextDay = DateTime(2026, 3, 18);

      expect(morning.isSameDayAs(evening), isTrue);
      expect(morning.isSameDayAs(nextDay), isFalse);
    });

    test('isToday, isYesterday and isTomorrow read the device clock', () {
      final now = DateTime.now();

      expect(now.isToday, isTrue);
      expect(now.subtract(const Duration(days: 1)).isYesterday, isTrue);
      expect(now.add(const Duration(days: 1)).isTomorrow, isTrue);
      expect(now.subtract(const Duration(days: 1)).isToday, isFalse);
    });

    test('remaining is clamped at zero for a window that has closed', () {
      // The 48 hour objection window: once it has passed the countdown must
      // read as "no time left", not as a negative duration.
      final past = DateTime.now().subtract(const Duration(hours: 2));

      expect(past.remaining, Duration.zero);
      expect(past.hasElapsed, isTrue);
    });

    test('remaining counts down a window that is still open', () {
      final future = DateTime.now().add(const Duration(hours: 48));

      expect(future.remaining.inHours, inInclusiveRange(47, 48));
      expect(future.hasElapsed, isFalse);
    });
  });
}
