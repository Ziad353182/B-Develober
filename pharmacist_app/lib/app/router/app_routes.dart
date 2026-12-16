/// Every route path and name in the application.
///
/// Declared as constants so navigation calls and deep links from push
/// notifications cannot drift apart from the router definition.
///
/// The splash route and the four shell destinations are declared. Feature
/// screens are not built yet, so the shell branches hold placeholders; each
/// feature replaces its branch's page when it adds its screens, and a detail
/// screen is declared outside the shell so it opens without the bar.
abstract final class AppRoutes {
  static const String splashPath = '/';
  static const String splashName = 'splash';

  static const String homePath = '/home';
  static const String homeName = 'home';
  static const String cartPath = '/cart';
  static const String cartName = 'cart';
  static const String requestsPath = '/requests';
  static const String requestsName = 'requests';
  static const String accountPath = '/account';
  static const String accountName = 'account';

  static const String requestDetailsName = 'requestDetails';

  /// The details screen for one prescription request, opened from the list.
  static String requestDetailsPath(String requestId) => '/requests/$requestId';

  static const String chosenOrderName = 'chosenOrder';

  /// The chosen-order screen for one request, opened after the patient picks
  /// this pharmacy.
  static String chosenOrderPath(String requestId) =>
      '/requests/$requestId/chosen-order';

  static const String warehouseDetailsName = 'warehouseDetails';

  /// One warehouse with its credit card and products.
  static String warehouseDetailsPath(String warehouseId) =>
      '/warehouses/$warehouseId';

  static const String creditRequestName = 'creditRequest';

  /// The credit activation form for one warehouse.
  static String creditRequestPath(String warehouseId) =>
      '/warehouses/$warehouseId/credit-request';
  static const String notificationsPath = '/notifications';
  static const String notificationsName = 'notifications';

  // Authentication ------------------------------------------------------
  //
  // The app's own paths. Sign-in is where a returning pharmacist starts, so
  // it is the application's initial location.

  /// The pharmacist sign-in form.
  static const String loginPath = '/login';
  static const String loginName = 'login';

  /// Where a signed-in pharmacist lands until the home screen exists. See
  /// `LoginSuccessPage`: this constant goes away with that screen.
  static const String loginSuccessPath = '/login/welcome';
  static const String loginSuccessName = 'loginSuccess';

  /// Password recovery, step one.
  ///
  /// A sibling of sign-in rather than a child of it: it is reached from the
  /// sign-in screen but it is not part of signing in, and a pharmacist who
  /// lands on it from a link has not failed to sign in first.
  static const String passwordRecoveryPath = '/password-recovery';
  static const String passwordRecoveryName = 'passwordRecovery';

  // Registration -------------------------------------------------------
  //
  // These are the app's own paths, not deep links the backend sends: the
  // registration flow is reached by opening the app, and nothing links into
  // it from outside.

  /// The pharmacy registration form.
  static const String registrationPath = '/registration';
  static const String registrationName = 'registration';

  /// Where a submitted registration waits for the administration.
  static const String registrationUnderReviewPath = '/registration/review';
  static const String registrationUnderReviewName = 'registrationUnderReview';

  /// Where a registration the administration sent back lands.
  static const String registrationRejectedPath = '/registration/rejected';
  static const String registrationRejectedName = 'registrationRejected';
}
