/// Every route path and name in the application.
///
/// Declared as constants so navigation calls and deep links from push
/// notifications cannot drift apart from the router definition.
abstract final class AppRoutes {
  static const String splashPath = '/';
  static const String splashName = 'splash';

  static const String notificationsPath = '/notifications';
  static const String notificationsName = 'notifications';
}
