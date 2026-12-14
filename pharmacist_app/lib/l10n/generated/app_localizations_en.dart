// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pharmacist';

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
  String get errorStorage => 'The app could not save your data on this device.';

  @override
  String get errorUnexpected => 'An unexpected error occurred.';

  @override
  String get stateEmptyTitle => 'Nothing here yet';

  @override
  String get stateErrorTitle => 'Something went wrong';

  @override
  String get stateOfflineTitle => 'You are offline';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionOk => 'OK';

  @override
  String get actionClose => 'Close';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionShowPassword => 'Show password';

  @override
  String get actionHidePassword => 'Hide password';

  @override
  String get actionSelect => 'Select';

  @override
  String get actionLoading => 'Loading';

  @override
  String get validationRequired => 'This field is required.';

  @override
  String get validationPhone =>
      'Enter a valid mobile number, for example 01012345678.';

  @override
  String get validationEmail => 'Enter a valid email address.';

  @override
  String validationPasswordLength(int count) {
    return 'The password must be at least $count characters.';
  }

  @override
  String get validationPasswordMatch => 'The two passwords do not match.';

  @override
  String get validationNumber => 'Enter a valid number.';

  @override
  String validationMinimum(int value) {
    return 'The value must be at least $value.';
  }

  @override
  String validationMaximum(int value) {
    return 'The value must be at most $value.';
  }

  @override
  String validationMinLength(int count) {
    return 'Enter at least $count characters.';
  }

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredMessage =>
      'This version is no longer supported. Update the app to continue.';

  @override
  String get updateAvailableMessage => 'A new version is available.';

  @override
  String get permissionDeniedTitle => 'Permission needed';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get imageUnavailable => 'Image unavailable';

  @override
  String get routeNotFoundTitle => 'Page not found';

  @override
  String get routeNotFoundMessage =>
      'This link does not open anything in the app. It may be out of date.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyMessage =>
      'Updates about your orders or account will appear here.';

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
  String get notificationsStaleMessage =>
      'Showing saved notifications. Check your connection and try again.';
}
