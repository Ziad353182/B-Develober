import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/validation/validators.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

import '../../support/test_harness.dart';

void main() {
  late AppLocalizations arabic;
  late AppLocalizations english;

  setUpAll(() async {
    arabic = await loadLocalizations(AppLocalizationConfig.arabic);
    english = await loadLocalizations(AppLocalizationConfig.english);
  });

  group('required', () {
    test('rejects null, empty and whitespace', () {
      final validators = Validators(english);

      expect(validators.required(null), english.validationRequired);
      expect(validators.required(''), english.validationRequired);
      expect(validators.required('   '), english.validationRequired);
    });

    test('accepts a value', () {
      expect(Validators(english).required('x'), isNull);
    });

    test('reports in the active language', () {
      expect(Validators(arabic).required(null), arabic.validationRequired);
      expect(
        Validators(arabic).required(null),
        isNot(english.validationRequired),
      );
    });
  });

  group('phone', () {
    test('accepts every Egyptian mobile prefix', () {
      final validators = Validators(english);

      for (final number in <String>[
        '01012345678',
        '01112345678',
        '01212345678',
        '01512345678',
      ]) {
        expect(validators.phone(number), isNull, reason: number);
      }
    });

    test('rejects an unassigned prefix, wrong length and non digits', () {
      final validators = Validators(english);

      expect(validators.phone('01312345678'), english.validationPhone);
      expect(validators.phone('0101234567'), english.validationPhone);
      expect(validators.phone('010123456789'), english.validationPhone);
      expect(validators.phone('0101234567a'), english.validationPhone);
    });

    test('is anchored, so a valid number inside junk is rejected', () {
      expect(
        Validators(english).phone('call 01012345678 now'),
        english.validationPhone,
      );
    });

    test('accepts a number typed on an Arabic keyboard', () {
      // The real case: Arabic-Indic digits. Without normalisation this is a
      // valid number the app calls invalid.
      expect(Validators(english).phone('٠١٠١٢٣٤٥٦٧٨'), isNull);
    });

    test('accepts Persian digits too', () {
      expect(Validators(english).phone('۰۱۰۱۲۳۴۵۶۷۸'), isNull);
    });
  });

  group('emailAddress', () {
    test('accepts a plausible address', () {
      final validators = Validators(english);

      expect(validators.emailAddress('pharmacist@example.com'), isNull);
      expect(validators.emailAddress('a.b+c@sub.example.co.uk'), isNull);
    });

    test('rejects a malformed one', () {
      final validators = Validators(english);

      expect(validators.emailAddress('nope'), english.validationEmail);
      expect(validators.emailAddress('a@b'), english.validationEmail);
      expect(
        validators.emailAddress('a b@example.com'),
        english.validationEmail,
      );
    });
  });

  group('password', () {
    test('rejects anything shorter than the minimum', () {
      expect(
        Validators(english).password('1234567'),
        english.validationPasswordLength(Validators.minPasswordLength),
      );
    });

    test('accepts the minimum length', () {
      expect(Validators(english).password('12345678'), isNull);
    });

    test('confirmation must match exactly', () {
      final validators = Validators(english);

      expect(validators.passwordConfirmation('abc', 'abc'), isNull);
      expect(
        validators.passwordConfirmation('abc', 'abd'),
        english.validationPasswordMatch,
      );
    });
  });

  group('quantity', () {
    test('accepts a number inside the bounds', () {
      expect(Validators(english).quantity('5', maximum: 10), isNull);
    });

    test('reports the bound that was crossed', () {
      final validators = Validators(english);

      expect(validators.quantity('0'), english.validationMinimum(1));
      expect(
        validators.quantity('11', maximum: 10),
        english.validationMaximum(10),
      );
    });

    test('rejects something that is not a number', () {
      expect(Validators(english).quantity('many'), english.validationNumber);
    });

    test('parses Arabic-Indic digits', () {
      // A quantity typed on an Arabic keyboard must parse, or the field
      // rejects a number the pharmacist can see on the screen.
      expect(Validators(english).quantity('٥', maximum: 10), isNull);
      expect(
        Validators(english).quantity('١١', maximum: 10),
        english.validationMaximum(10),
      );
    });
  });

  group('minLength', () {
    test('counts the trimmed value', () {
      final validators = Validators(english);

      expect(validators.minLength('abc  ', 3), isNull);
      expect(validators.minLength('ab   ', 3), english.validationMinLength(3));
    });
  });

  group('combine', () {
    test('returns the first failure and stops', () {
      final validators = Validators(english);
      var secondRan = false;

      final validate = validators.combine(<String? Function(String?)>[
        validators.required,
        (value) {
          secondRan = true;
          return 'never reached';
        },
      ]);

      expect(validate(''), english.validationRequired);
      expect(secondRan, isFalse);
    });

    test('returns null when every validator passes', () {
      final validators = Validators(english);

      final validate = validators.combine(<String? Function(String?)>[
        validators.required,
        (value) => validators.minLength(value, 2),
      ]);

      expect(validate('ok'), isNull);
    });
  });
}
