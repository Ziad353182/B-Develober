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
}
