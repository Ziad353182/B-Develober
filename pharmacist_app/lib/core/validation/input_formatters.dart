import 'package:flutter/services.dart';

/// Input formatters shared by the forms.
///
/// A formatter here must never enforce a rule the validators do not already
/// enforce. It exists to stop a keystroke that could only ever be rejected —
/// a letter in a phone number — not to add a rule of its own.
abstract final class AppInputFormatters {
  /// Western and Arabic-Indic digits only.
  ///
  /// Both scripts are allowed because the validators normalise digits before
  /// judging them: a number typed on an Arabic keyboard is the same number.
  static final TextInputFormatter digitsOnly =
      FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]'));

  /// A national mobile number as `Validators.egyptianMobile` defines it:
  /// eleven digits and nothing else.
  ///
  /// The limit is the validator's own rule applied one keystroke earlier, not
  /// a new one — a twelfth digit could only ever fail validation.
  static final List<TextInputFormatter> phone = <TextInputFormatter>[
    digitsOnly,
    LengthLimitingTextInputFormatter(11),
  ];
}
