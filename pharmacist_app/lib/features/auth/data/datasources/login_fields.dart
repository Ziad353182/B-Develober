/// The keys a sign-in validation error arrives under.
///
/// These are the contract's, not the app's. ASP.NET Core returns model-state
/// errors keyed by the camelCased DTO property name, and `LoginRequestDto`
/// (section 2.1) declares `EmailOrPhone` and `Password` — so a 400 from
/// `/api/auth/login` keys its `errors` map by exactly these two strings.
abstract final class LoginFields {
  static const String emailOrPhone = 'emailOrPhone';
  static const String password = 'password';
}
