/// Every route path and name in the application.
///
/// Declared as constants so navigation calls and deep links from push
/// notifications cannot drift apart from the router definition.
///
/// **No feature routes are declared yet.** The screens the app will have are
/// not built, and a path invented now would be a path the push payloads and the
/// backend's deep links have to match later. Each feature adds its own constants
/// here when it adds its screens.
abstract final class AppRoutes {
  static const String splashPath = '/';
  static const String splashName = 'splash';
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
