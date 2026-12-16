/// The names the app uses for the registration form's fields.
///
/// A `ValidationFailure` arrives as a map keyed by field, and a screen has to
/// know which of its inputs a key belongs to. **These names are the app's
/// own.** They are not taken from a contract, because there is no contract
/// yet; when the real one lands, either the backend uses these names or this
/// file gains the translation, and nothing else moves.
abstract final class RegistrationFields {
  static const String pharmacyName = 'pharmacy_name';
  static const String pharmacistName = 'pharmacist_name';
  static const String phone = 'phone';
  static const String licenceNumber = 'licence_number';
  static const String licenceDocument = 'licence_document';
  static const String password = 'password';
}
