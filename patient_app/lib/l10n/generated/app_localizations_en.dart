// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Patient';

  @override
  String get errorNetwork =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorTimeout =>
      'The connection is taking too long. Please try again.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get errorUnauthorized =>
      'Your session has ended. Please sign in again.';

  @override
  String get errorForbidden => 'You do not have permission to do this.';

  @override
  String get errorValidation => 'Please check the information you entered.';

  @override
  String get errorUnexpected => 'An unexpected error occurred.';

  @override
  String get actionRetry => 'Try again';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyMessage =>
      'Updates about your orders will appear here.';

  @override
  String notificationsUnreadLabel(String count) {
    return 'You have $count unread notifications';
  }

  @override
  String get notificationsPermissionTitle => 'App notifications';

  @override
  String get notificationsPermissionMessage =>
      'Turn on app notifications so order updates and important messages reach you in time.';

  @override
  String get notificationsPermissionAction => 'Turn on notifications';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get notificationsStaleMessage =>
      'Showing saved notifications. Check your connection and try again.';
}
