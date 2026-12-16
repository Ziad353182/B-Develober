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
  String get registrationTitle => 'Register a new pharmacy';

  @override
  String get registrationSubtitle =>
      'Enter the pharmacy\'s details. The administration reviews them before search and purchasing are enabled.';

  @override
  String get registrationPharmacyNameLabel => 'Pharmacy name';

  @override
  String get registrationPharmacyNameHint =>
      'The pharmacy\'s name as it appears on the licence';

  @override
  String get registrationPharmacistNameLabel => 'Responsible pharmacist';

  @override
  String get registrationPharmacistNameHint => 'Full name';

  @override
  String get registrationPhoneLabel => 'Phone number';

  @override
  String get registrationPhoneHint => '01XXXXXXXXX';

  @override
  String get registrationLicenceNumberLabel => 'Licence number';

  @override
  String get registrationLicenceNumberHint => 'Practice licence number';

  @override
  String get registrationLicenceUploadTitle => 'Upload the licence';

  @override
  String get registrationLicenceUploadFormats => 'PDF, PNG or JPG';

  @override
  String get registrationLicenceUploadChange => 'Replace the file';

  @override
  String get registrationLicenceUploadSelected => 'Licence attached';

  @override
  String get registrationLocationLabel => 'Pharmacy location';

  @override
  String get registrationLocationTitle =>
      'Pick the pharmacy\'s location on the map';

  @override
  String get registrationLocationSubtitle =>
      'Used to work out which warehouses cover your area';

  @override
  String get registrationPasswordLabel => 'Password';

  @override
  String get registrationPasswordHint => 'At least 8 characters';

  @override
  String get registrationTermsAgreement =>
      'I agree to the terms and conditions and the privacy policy';

  @override
  String get registrationSubmit => 'Send for review';

  @override
  String get registrationHaveAccount => 'Already have an account?';

  @override
  String get registrationSignIn => 'Sign in';

  @override
  String get registrationSubmitFailedTitle => 'The request could not be sent';

  @override
  String get registrationUnderReviewPill => 'Under review';

  @override
  String get registrationUnderReviewTitle => 'Your request is under review';

  @override
  String get registrationUnderReviewMessage =>
      'We have received your details. The administration is reviewing your account and you will be notified once it is approved.';

  @override
  String get registrationUnderReviewIllustration =>
      'A document being examined under a magnifying glass';

  @override
  String get registrationRejectedPill => 'Needs changes';

  @override
  String get registrationRejectedTitle => 'The request was not approved';

  @override
  String get registrationRejectedMessage =>
      'Read the administration\'s notes below, then correct the details and send them again.';

  @override
  String get registrationRejectedIllustration =>
      'A document marked as rejected';

  @override
  String get registrationAdminNotesTitle => 'Administration notes';

  @override
  String get registrationEditDetails => 'Edit the details';

  @override
  String get demoMapScreenPending =>
      'Demo build: the map screen has not been built yet, so no location is attached.';

  @override
  String get loginTitle => 'Welcome back, doctor';

  @override
  String get loginSubtitle =>
      'Sign in to the pharmacy\'s account to follow your orders and offers.';

  @override
  String get loginPhoneLabel => 'Phone number';

  @override
  String get loginPhoneHint => '01XXXXXXXXX';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginForgotPassword => 'Forgot your password?';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginRegisterPharmacy => 'Register your pharmacy';

  @override
  String get loginFailedTitle => 'Could not sign in';

  @override
  String get loginSuccessPill => 'Signed in';

  @override
  String get loginSuccessTitle => 'Welcome';

  @override
  String get loginSuccessMessage =>
      'You are signed in. The home screen has not been built in this version.';

  @override
  String get loginSuccessIllustration => 'A tick inside a circle';

  @override
  String get demoForgotPasswordPending =>
      'Demo build: the approved design has no password-recovery screen, so it has not been built.';
}
