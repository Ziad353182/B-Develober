/// The names the app uses for the sign-in form's fields.
///
/// A `ValidationFailure` arrives as a map keyed by field, and the screen has
/// to know which of its inputs a key belongs to. **These names are the app's
/// own.** They are not taken from a contract, because there is no contract
/// yet; when the real one lands, either the backend uses these names or this
/// file gains the translation, and nothing else moves.
///
/// They match `RegistrationFields.phone` and `RegistrationFields.password`
/// deliberately: it is the same pharmacy and the same two values.
abstract final class LoginFields {
  static const String phone = 'phone';
  static const String password = 'password';
}
