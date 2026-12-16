abstract final class AppRoutes {
  /// The pharmacist home screen.
  static const String homePath = '/home';
  static const String homeName = 'home';

  static const String splashPath = '/';
  static const String splashName = 'splash';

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
