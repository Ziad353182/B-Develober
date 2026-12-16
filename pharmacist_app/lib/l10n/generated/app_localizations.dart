import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application name shown in the task switcher and on screen
  ///
  /// In en, this message translates to:
  /// **'Pharmacist'**
  String get appTitle;

  /// Shown when the device cannot reach the server
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNetwork;

  /// Shown when a request exceeds the configured timeout
  ///
  /// In en, this message translates to:
  /// **'The connection is taking too long. Please try again.'**
  String get errorTimeout;

  /// Shown when the backend answers with an error status
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get errorServer;

  /// Shown when the session expired or was revoked
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorUnauthorized;

  /// Shown when the account lacks the required permission
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errorForbidden;

  /// Shown when the backend rejects submitted fields
  ///
  /// In en, this message translates to:
  /// **'Please check the information you entered.'**
  String get errorValidation;

  /// Shown when secure storage or preferences fail to read or write
  ///
  /// In en, this message translates to:
  /// **'The app could not save your data on this device.'**
  String get errorStorage;

  /// Fallback error message
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get errorUnexpected;

  /// Title of the empty state, shown when a request succeeded and returned no items
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get stateEmptyTitle;

  /// Title of the error state, shown above the failure message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get stateErrorTitle;

  /// Title of the offline state, shown when the device cannot reach the server
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get stateOfflineTitle;

  /// Label of the button that repeats a failed operation
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// Dismisses a dialog without performing its action
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Performs the action a confirmation dialog describes
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// Dismisses an informational dialog
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// Tooltip of the button that closes a sheet or a dialog
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Tooltip of the button that empties a search field
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// Placeholder and label of a search field
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// Tooltip of the control that reveals a password
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get actionShowPassword;

  /// Tooltip of the control that hides a password
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get actionHidePassword;

  /// Placeholder of a select field with no value chosen
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get actionSelect;

  /// Accessibility label of a progress indicator
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get actionLoading;

  /// Shown when a required field is left empty
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get validationRequired;

  /// Shown when a mobile number does not match the Egyptian format
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number, for example 01012345678.'**
  String get validationPhone;

  /// Shown when an email address is malformed
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmail;

  /// Shown when a password is shorter than the minimum
  ///
  /// In en, this message translates to:
  /// **'The password must be at least {count} characters.'**
  String validationPasswordLength(int count);

  /// Shown when a password confirmation differs from the password
  ///
  /// In en, this message translates to:
  /// **'The two passwords do not match.'**
  String get validationPasswordMatch;

  /// Shown when a numeric field contains something other than a number
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get validationNumber;

  /// Shown when a number is below the allowed minimum
  ///
  /// In en, this message translates to:
  /// **'The value must be at least {value}.'**
  String validationMinimum(int value);

  /// Shown when a number is above the allowed maximum
  ///
  /// In en, this message translates to:
  /// **'The value must be at most {value}.'**
  String validationMaximum(int value);

  /// Shown when a text field is shorter than the minimum length
  ///
  /// In en, this message translates to:
  /// **'Enter at least {count} characters.'**
  String validationMinLength(int count);

  /// Name of the Arabic language, always written in Arabic
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Name of the English language, always written in English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Title of the screen shown when the installed version is below the required minimum
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// Body of the forced update screen
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Update the app to continue.'**
  String get updateRequiredMessage;

  /// Body of the optional update prompt
  ///
  /// In en, this message translates to:
  /// **'A new version is available.'**
  String get updateAvailableMessage;

  /// Title shown when a device permission was refused
  ///
  /// In en, this message translates to:
  /// **'Permission needed'**
  String get permissionDeniedTitle;

  /// Sends the user to the system settings page for this app
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionOpenSettings;

  /// Accessibility label shown in place of an image that failed to load
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get imageUnavailable;

  /// Title shown when a deep link points at a route that does not exist
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get routeNotFoundTitle;

  /// Body of the unknown-route screen
  ///
  /// In en, this message translates to:
  /// **'This link does not open anything in the app. It may be out of date.'**
  String get routeNotFoundMessage;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Updates about your orders or account will appear here.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsUnreadLabel.
  ///
  /// In en, this message translates to:
  /// **'You have {count} unread notifications'**
  String notificationsUnreadLabel(String count);

  /// No description provided for @notificationsPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'App notifications'**
  String get notificationsPermissionTitle;

  /// No description provided for @notificationsPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on app notifications so order updates and important messages reach you in time.'**
  String get notificationsPermissionMessage;

  /// No description provided for @notificationsPermissionAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get notificationsPermissionAction;

  /// Shown above the inbox when the list comes from the saved cache because the connection failed
  ///
  /// In en, this message translates to:
  /// **'Showing saved notifications. Check your connection and try again.'**
  String get notificationsStaleMessage;
  /// Title of the pharmacy registration form
  ///
  /// In en, this message translates to:
  /// **'Register a new pharmacy'**
  String get registrationTitle;

  /// Explains what happens after the registration form is submitted
  ///
  /// In en, this message translates to:
  /// **'Enter the pharmacy\'s details. The administration reviews them before search and purchasing are enabled.'**
  String get registrationSubtitle;

  /// Label of the pharmacy name field
  ///
  /// In en, this message translates to:
  /// **'Pharmacy name'**
  String get registrationPharmacyNameLabel;

  /// Placeholder of the pharmacy name field
  ///
  /// In en, this message translates to:
  /// **'The pharmacy\'s name as it appears on the licence'**
  String get registrationPharmacyNameHint;

  /// Label of the field naming the pharmacist accountable for the pharmacy
  ///
  /// In en, this message translates to:
  /// **'Responsible pharmacist'**
  String get registrationPharmacistNameLabel;

  /// Placeholder of the responsible pharmacist field
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get registrationPharmacistNameHint;

  /// Label of the phone number field
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get registrationPhoneLabel;

  /// Placeholder showing the shape of an Egyptian mobile number
  ///
  /// In en, this message translates to:
  /// **'01XXXXXXXXX'**
  String get registrationPhoneHint;

  /// Label of the practice licence number field
  ///
  /// In en, this message translates to:
  /// **'Licence number'**
  String get registrationLicenceNumberLabel;

  /// Placeholder of the licence number field
  ///
  /// In en, this message translates to:
  /// **'Practice licence number'**
  String get registrationLicenceNumberHint;

  /// Call to action inside the licence upload box
  ///
  /// In en, this message translates to:
  /// **'Upload the licence'**
  String get registrationLicenceUploadTitle;

  /// The file types the licence upload accepts
  ///
  /// In en, this message translates to:
  /// **'PDF, PNG or JPG'**
  String get registrationLicenceUploadFormats;

  /// Action that swaps an already attached licence file for another
  ///
  /// In en, this message translates to:
  /// **'Replace the file'**
  String get registrationLicenceUploadChange;

  /// Accessibility label of the upload box once a file is attached
  ///
  /// In en, this message translates to:
  /// **'Licence attached'**
  String get registrationLicenceUploadSelected;

  /// Label above the control that opens the map
  ///
  /// In en, this message translates to:
  /// **'Pharmacy location'**
  String get registrationLocationLabel;

  /// Title of the row that opens the map picker
  ///
  /// In en, this message translates to:
  /// **'Pick the pharmacy\'s location on the map'**
  String get registrationLocationTitle;

  /// Explains why the location is asked for
  ///
  /// In en, this message translates to:
  /// **'Used to work out which warehouses cover your area'**
  String get registrationLocationSubtitle;

  /// Label of the password field on the registration form
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get registrationPasswordLabel;

  /// Placeholder of the registration password field
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get registrationPasswordHint;

  /// Label of the checkbox that accepts the terms
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms and conditions and the privacy policy'**
  String get registrationTermsAgreement;

  /// Label of the button that submits the registration
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get registrationSubmit;

  /// Precedes the link to the sign-in screen
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registrationHaveAccount;

  /// Link from the registration form to the sign-in screen
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get registrationSignIn;

  /// Title of the banner shown when submitting the registration failed
  ///
  /// In en, this message translates to:
  /// **'The request could not be sent'**
  String get registrationSubmitFailedTitle;

  /// Status pill on the screen shown after a registration is submitted
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get registrationUnderReviewPill;

  /// Title of the screen shown after a registration is submitted
  ///
  /// In en, this message translates to:
  /// **'Your request is under review'**
  String get registrationUnderReviewTitle;

  /// Body of the screen shown after a registration is submitted
  ///
  /// In en, this message translates to:
  /// **'We have received your details. The administration is reviewing your account and you will be notified once it is approved.'**
  String get registrationUnderReviewMessage;

  /// Accessibility description of the under-review illustration
  ///
  /// In en, this message translates to:
  /// **'A document being examined under a magnifying glass'**
  String get registrationUnderReviewIllustration;

  /// Status pill on the screen shown when a registration was sent back
  ///
  /// In en, this message translates to:
  /// **'Needs changes'**
  String get registrationRejectedPill;

  /// Title of the screen shown when a registration was sent back
  ///
  /// In en, this message translates to:
  /// **'The request was not approved'**
  String get registrationRejectedTitle;

  /// Body of the screen shown when a registration was sent back
  ///
  /// In en, this message translates to:
  /// **'Read the administration\'s notes below, then correct the details and send them again.'**
  String get registrationRejectedMessage;

  /// Accessibility description of the rejected illustration
  ///
  /// In en, this message translates to:
  /// **'A document marked as rejected'**
  String get registrationRejectedIllustration;

  /// Heading of the block carrying the reviewer's notes
  ///
  /// In en, this message translates to:
  /// **'Administration notes'**
  String get registrationAdminNotesTitle;

  /// Button that returns a rejected applicant to the registration form
  ///
  /// In en, this message translates to:
  /// **'Edit the details'**
  String get registrationEditDetails;

  /// Placeholder shown when the undesigned map picker is tapped. Remove with the demo data source.
  ///
  /// In en, this message translates to:
  /// **'Demo build: the map screen has not been built yet, so no location is attached.'**
  String get demoMapScreenPending;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, doctor'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the pharmacy\'s account to follow your orders and offers.'**
  String get loginSubtitle;

  /// No description provided for @loginPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get loginPhoneLabel;

  /// No description provided for @loginPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'01XXXXXXXXX'**
  String get loginPhoneHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordHint;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get loginForgotPassword;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get loginNoAccount;

  /// No description provided for @loginRegisterPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Register your pharmacy'**
  String get loginRegisterPharmacy;

  /// No description provided for @loginFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in'**
  String get loginFailedTitle;

  /// No description provided for @loginSuccessPill.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get loginSuccessPill;

  /// No description provided for @loginSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get loginSuccessTitle;

  /// No description provided for @loginSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'You are signed in. The home screen has not been built in this version.'**
  String get loginSuccessMessage;

  /// No description provided for @loginSuccessIllustration.
  ///
  /// In en, this message translates to:
  /// **'A tick inside a circle'**
  String get loginSuccessIllustration;

  /// No description provided for @demoForgotPasswordPending.
  ///
  /// In en, this message translates to:
  /// **'Demo build: the approved design has no password-recovery screen, so it has not been built.'**
  String get demoForgotPasswordPending;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
