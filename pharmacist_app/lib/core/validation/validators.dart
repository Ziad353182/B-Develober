import '../../l10n/generated/app_localizations.dart';
import '../extensions/string_extensions.dart';

/// Field validators for forms.
///
/// These save a round trip and nothing more. **The backend is the authority on
/// every rule here.** A licence number this file accepts may still be rejected,
/// a password this file accepts may fail a server-side policy, and a mobile
/// number that passes may not exist. Never treat a passing validator as
/// permission to skip handling a `ValidationFailure`, and never add a rule here
/// that the backend does not also enforce — the client is the copy that an
/// attacker controls.
///
/// Each validator returns `null` when the value is acceptable and a translated
/// message when it is not, which is the signature Flutter's form fields expect.
class Validators {
  const Validators(this._l10n);

  final AppLocalizations _l10n;

  /// Egyptian mobile numbers: eleven digits, `010`, `011`, `012` or `015`.
  ///
  /// Anchored at both ends so a longer string containing a valid number is not
  /// accepted. The country code is deliberately absent: the design's field
  /// shows `+20` as a prefix, so the user types the national number.
  static final RegExp egyptianMobile = RegExp(r'^01[0125]\d{8}$');

  /// Deliberately permissive. Anything stricter rejects addresses that work,
  /// and only the confirmation email proves an address is real.
  static final RegExp email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  /// Shortest password the app accepts before asking the backend.
  static const int minPasswordLength = 8;

  /// A value must be present.
  String? required(String? value) {
    if (value == null || value.isBlank) {
      return _l10n.validationRequired;
    }
    return null;
  }

  /// A present, well formed Egyptian mobile number.
  ///
  /// The digits are normalised first, so a number typed on an Arabic keyboard
  /// is judged on what it means rather than on which digits were used.
  String? phone(String? value) {
    final missing = required(value);
    if (missing != null) {
      return missing;
    }
    final normalised = value!.trim().withWesternDigits;
    if (!egyptianMobile.hasMatch(normalised)) {
      return _l10n.validationPhone;
    }
    return null;
  }

  /// A present value that is either an email address or a mobile number.
  ///
  /// This is the sign-in field. `LoginRequestDto.EmailOrPhone` is one field
  /// that takes either, and the backend decides which it got by looking the
  /// account up by email first and then by phone (API contract, section
  /// 3.1.6). The app makes the same decision the same way round, so that the
  /// message it shows names the thing the pharmacist was actually typing.
  ///
  /// An `@` is what tells them apart. Nothing else could: an address and a
  /// number share no other marker, and guessing from length would reject a
  /// short address.
  String? emailOrPhone(String? value) {
    final missing = required(value);
    if (missing != null) {
      return missing;
    }
    return value!.contains('@') ? emailAddress(value) : phone(value);
  }

  /// A present, plausible email address.
  String? emailAddress(String? value) {
    final missing = required(value);
    if (missing != null) {
      return missing;
    }
    if (!email.hasMatch(value!.trim())) {
      return _l10n.validationEmail;
    }
    return null;
  }

  /// A password long enough to be worth sending.
  ///
  /// Length only. Composition rules (an upper case letter, a symbol) belong to
  /// the backend's policy, and duplicating a policy that can change server-side
  /// is how a client starts rejecting passwords the server would accept.
  String? password(String? value) {
    final missing = required(value);
    if (missing != null) {
      return missing;
    }
    if (value!.length < minPasswordLength) {
      return _l10n.validationPasswordLength(minPasswordLength);
    }
    return null;
  }

  /// The second password field, checked against the first.
  String? passwordConfirmation(String? value, String? password) {
    final missing = required(value);
    if (missing != null) {
      return missing;
    }
    if (value != password) {
      return _l10n.validationPasswordMatch;
    }
    return null;
  }

  /// A whole number, optionally within bounds.
  ///
  /// Used by the quantity field on an order line. Digits are normalised, so
  /// `٥` is five.
  String? quantity(String? value, {int minimum = 1, int? maximum}) {
    final missing = required(value);
    if (missing != null) {
      return missing;
    }
    final parsed = int.tryParse(value!.trim().withWesternDigits);
    if (parsed == null) {
      return _l10n.validationNumber;
    }
    if (parsed < minimum) {
      return _l10n.validationMinimum(minimum);
    }
    if (maximum != null && parsed > maximum) {
      return _l10n.validationMaximum(maximum);
    }
    return null;
  }

  /// At least [length] characters, whitespace trimmed.
  String? minLength(String? value, int length) {
    final missing = required(value);
    if (missing != null) {
      return missing;
    }
    if (value!.trim().length < length) {
      return _l10n.validationMinLength(length);
    }
    return null;
  }

  /// Runs [validators] in order and returns the first message.
  ///
  /// Stopping at the first keeps the field reporting one problem at a time;
  /// a field that lists three is a field nobody reads.
  String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) => (value) {
    for (final validate in validators) {
      final message = validate(value);
      if (message != null) {
        return message;
      }
    }
    return null;
  };
}
