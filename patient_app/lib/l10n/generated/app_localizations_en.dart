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
  String get actionClose => 'Close';

  @override
  String get actionLoading => 'Loading';

  @override
  String get stateErrorTitle => 'Something went wrong';

  @override
  String get stateOfflineTitle => 'You are offline';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyMessage =>
      'Updates about your orders will appear here.';

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterUnread => 'Unread';

  @override
  String get notificationsFilterRead => 'Read';

  @override
  String get notificationsFilterLabel => 'Filter notifications';

  @override
  String get notificationsEmptyUnreadTitle => 'No unread notifications';

  @override
  String get notificationsEmptyUnreadMessage =>
      'You\'re all caught up. New updates will appear here.';

  @override
  String get notificationsEmptyReadTitle => 'No read notifications';

  @override
  String get notificationsEmptyReadMessage =>
      'Notifications you open will appear here.';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsYesterday => 'Yesterday';

  @override
  String get notificationsJustNow => 'Just now';

  @override
  String get notificationsUnreadMarker => 'Unread';

  @override
  String notificationsMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String notificationsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String notificationsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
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

  @override
  String get notificationsLoadErrorMessage => 'Could not load notifications.';

  @override
  String get notificationsMarkReadErrorMessage =>
      'Could not mark the notification as read.';

  @override
  String get notificationsSkeletonBody =>
      'A new message just arrived. Open it to read the full details and reply while you can.';

  @override
  String get notificationsChannelOrdersName => 'Orders';

  @override
  String get notificationsChannelOrdersDescription =>
      'Pharmacy replies and updates to your order status';

  @override
  String get notificationsChannelAlertsName => 'System alerts';

  @override
  String get notificationsChannelAlertsDescription =>
      'Important platform alerts for your account and orders';
}
