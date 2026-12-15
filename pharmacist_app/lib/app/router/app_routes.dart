/// Every route path and name in the application.
///
/// Declared as constants so navigation calls and deep links from push
/// notifications cannot drift apart from the router definition.
///
/// Feature routes are added here alongside their screens so navigation calls
/// and deep links use the same paths.
abstract final class AppRoutes {
  static const String homePath = '/';
  static const String homeName = 'home';
  // static const String splashPath = '/';
  // static const String splashName = 'splash';
}
