/// What a pharmacist types on the sign-in screen.
///
/// A value object, not a DTO. **There is no `toJson` here on purpose**: no
/// sign-in contract exists yet, and a field name written now would be a guess
/// the real data source has to unpick. Mapping belongs to the data source that
/// speaks to the real endpoint.
class PharmacistCredentials {
  const PharmacistCredentials({required this.phone, required this.password});

  /// The national mobile number, Western digits, no country code — the same
  /// identifier the registration form collects. See `Validators.phone`.
  final String phone;

  /// Never logged, never written to storage by this layer, and held only
  /// until the request completes.
  final String password;
}
