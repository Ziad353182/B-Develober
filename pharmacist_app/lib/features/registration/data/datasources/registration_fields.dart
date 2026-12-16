/// The names the app uses for the registration form's fields.
///
/// A `ValidationFailure` arrives as a map keyed by field, and a screen has to
/// know which of its inputs a key belongs to.
///
/// **These keys will not match the backend.** ASP.NET returns model-state
/// errors keyed by the camelCased DTO path, so a rejected
/// `CreatePharamactDto` would key on `name`, `ownerPhone`,
/// `owner.user.email` and so on — none of which appear below. They are not
/// corrected here because the request itself cannot be built yet: the form
/// is missing about ten of the DTO's required values (see
/// `docs/api-contract-gaps.md`, section 4.2), and the final key set depends
/// on which fields the form ends up with.
///
/// Whoever wires the real data source has to rewrite this file and the
/// screen's `errorText` lookups together. Until then these names are the
/// demo source's own, and they work only with it.
abstract final class RegistrationFields {
  static const String pharmacyName = 'pharmacy_name';
  static const String pharmacistName = 'pharmacist_name';
  static const String phone = 'phone';
  static const String licenceNumber = 'licence_number';
  static const String licenceDocument = 'licence_document';
  static const String password = 'password';
}
