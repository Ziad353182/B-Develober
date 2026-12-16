/// What a pharmacist types on the sign-in screen.
///
/// A value object, not a DTO: mapping to `LoginRequestDto` belongs to the
/// data source that speaks to the endpoint.
class PharmacistCredentials {
  const PharmacistCredentials({
    required this.emailOrPhone,
    required this.password,
  });

  /// One field that holds either an email address or a phone number.
  ///
  /// This is the contract's shape, not a convenience: `LoginRequestDto` has a
  /// single `EmailOrPhone` (section 2.1), and the backend looks the account
  /// up by email first, then by phone (section 3.1.6). Splitting it into two
  /// fields here would mean guessing which one the pharmacist meant and
  /// sending the wrong one.
  final String emailOrPhone;

  /// Never logged, never written to storage by this layer, and held only
  /// until the request completes.
  final String password;
}
