/// Every bundled illustration, named for the state it shows.
///
/// The same rule as `AppIcons`: a screen names a role, never a path. When the
/// design replaces an illustration it is replaced here, not in each screen
/// that happens to draw it.
abstract final class AppImages {
  static const String _base = 'assets/illustrations';

  /// Shown when the inbox loaded and has nothing in it.
  static const String notificationsEmpty = '$_base/notifications_empty.svg';

  static const List<String> all = <String>[notificationsEmpty];
}
