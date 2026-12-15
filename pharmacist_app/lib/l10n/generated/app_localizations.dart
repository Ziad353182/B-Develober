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

  /// Label of the home destination in the bottom navigation bar
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Label of the cart destination in the bottom navigation bar
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get navCart;

  /// Label of the raised centre destination in the bottom navigation bar
  ///
  /// In en, this message translates to:
  /// **'Prescription request'**
  String get navPrescriptionRequest;

  /// Label of the account destination in the bottom navigation bar
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// Title of the prescription request list screen
  ///
  /// In en, this message translates to:
  /// **'Prescription requests'**
  String get requestsTitle;

  /// Filter chip showing every prescription request
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get requestFilterAll;

  /// Filter chip showing only new prescription requests
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get requestFilterNew;

  /// Filter chip showing delivered prescription requests
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get requestFilterDelivered;

  /// Filter chip showing cancelled prescription requests
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get requestFilterCancelled;

  /// Button on a request card that opens the request details
  ///
  /// In en, this message translates to:
  /// **'Review prescription'**
  String get requestReviewPrescription;

  /// Request identifier line on a request card
  ///
  /// In en, this message translates to:
  /// **'Medicine request {number}'**
  String requestNumberLabel(String number);

  /// Area and distance line on a request card
  ///
  /// In en, this message translates to:
  /// **'{area} · {distance} away'**
  String requestAreaAndDistance(String area, String distance);

  /// How long ago a request arrived, on its card
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Just now} =1{1 minute ago} other{{count} minutes ago}}'**
  String requestMinutesAgo(int count);

  /// Countdown badge on a new request card, remaining response time as minutes:seconds
  ///
  /// In en, this message translates to:
  /// **'{remaining} min left'**
  String requestCountdownBadge(String remaining);

  /// Badge shown on a request whose response deadline has passed
  ///
  /// In en, this message translates to:
  /// **'Response window closed'**
  String get requestResponseExpired;

  /// Title of the empty prescription request list
  ///
  /// In en, this message translates to:
  /// **'No requests yet!'**
  String get requestsEmptyTitle;

  /// Explanation under the empty prescription request list title
  ///
  /// In en, this message translates to:
  /// **'When a patient sends you a prescription, you will find the request here.'**
  String get requestsEmptyMessage;

  /// Unit word for a distance under one kilometre
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get requestDistanceMetre;

  /// Unit word for a distance of one kilometre or more
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get requestDistanceKilometre;

  /// No description provided for @requestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get requestDetailsTitle;

  /// No description provided for @attachedPrescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Attached prescription'**
  String get attachedPrescriptionTitle;

  /// No description provided for @attachedPrescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Review the prescription manually, then set each medicine availability and price.'**
  String get attachedPrescriptionHint;

  /// No description provided for @patientNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Patient notes'**
  String get patientNotesTitle;

  /// No description provided for @availabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Item availability'**
  String get availabilityTitle;

  /// No description provided for @availabilityFull.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get availabilityFull;

  /// No description provided for @availabilityPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get availabilityPartial;

  /// No description provided for @availabilityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get availabilityUnavailable;

  /// No description provided for @prescriptionPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Prescription price'**
  String get prescriptionPriceLabel;

  /// No description provided for @prescriptionPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Price in Egyptian pounds'**
  String get prescriptionPriceHint;

  /// No description provided for @pharmacistNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist notes'**
  String get pharmacistNotesLabel;

  /// No description provided for @pharmacistNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note to the patient when an alternative or clarification is available'**
  String get pharmacistNotesHint;

  /// No description provided for @sendOfferAction.
  ///
  /// In en, this message translates to:
  /// **'Send offer'**
  String get sendOfferAction;

  /// No description provided for @availabilityRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose the item availability first.'**
  String get availabilityRequiredMessage;

  /// No description provided for @priceRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'A price is required when the full prescription is available.'**
  String get priceRequiredMessage;

  /// No description provided for @pricePositiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter a price greater than zero.'**
  String get pricePositiveMessage;

  /// No description provided for @priceNotAllowedMessage.
  ///
  /// In en, this message translates to:
  /// **'A price is shown only when the full prescription is available.'**
  String get priceNotAllowedMessage;

  /// No description provided for @sendSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Your reply was sent'**
  String get sendSuccessTitle;

  /// No description provided for @sendSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the patient to choose. If they pick your pharmacy, you will receive their details, prescription and address.'**
  String get sendSuccessMessage;

  /// No description provided for @viewRequestAction.
  ///
  /// In en, this message translates to:
  /// **'View request'**
  String get viewRequestAction;

  /// No description provided for @backToOffersAction.
  ///
  /// In en, this message translates to:
  /// **'Back to offers'**
  String get backToOffersAction;

  /// No description provided for @sendFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'Sending failed'**
  String get sendFailureTitle;

  /// No description provided for @sendFailureMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while sending your reply. Try again and you will continue where you stopped.'**
  String get sendFailureMessage;

  /// No description provided for @retrySendAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retrySendAction;

  /// No description provided for @orderStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Order status'**
  String get orderStatusTitle;

  /// No description provided for @orderStatusChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen'**
  String get orderStatusChosen;

  /// No description provided for @orderStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get orderStatusPreparing;

  /// No description provided for @orderStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get orderStatusReady;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// No description provided for @orderTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String orderTodayAt(String time);

  /// No description provided for @orderSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummaryTitle;

  /// No description provided for @onePrescriptionImage.
  ///
  /// In en, this message translates to:
  /// **'One image'**
  String get onePrescriptionImage;

  /// No description provided for @viewPrescriptionAction.
  ///
  /// In en, this message translates to:
  /// **'View prescription'**
  String get viewPrescriptionAction;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @noNotesText.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noNotesText;

  /// No description provided for @patientInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Patient details'**
  String get patientInfoTitle;

  /// No description provided for @patientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get patientNameLabel;

  /// No description provided for @patientPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get patientPhoneLabel;

  /// No description provided for @patientAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get patientAddressLabel;

  /// No description provided for @openOnMapAction.
  ///
  /// In en, this message translates to:
  /// **'Open on map'**
  String get openOnMapAction;

  /// No description provided for @contactHiddenMessage.
  ///
  /// In en, this message translates to:
  /// **'Patient details appear after the patient chooses your pharmacy.'**
  String get contactHiddenMessage;

  /// No description provided for @chatOpenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Patient chat'**
  String get chatOpenTooltip;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with {name}'**
  String chatTitle(String name);

  /// No description provided for @chatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Write your message...'**
  String get chatInputHint;

  /// No description provided for @chatSendTooltip.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chatSendTooltip;

  /// No description provided for @warehouseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a medicine'**
  String get warehouseSearchHint;

  /// No description provided for @creditCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit purchase'**
  String get creditCardTitle;

  /// No description provided for @creditNotActivatedForPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Not activated for your pharmacy'**
  String get creditNotActivatedForPharmacy;

  /// No description provided for @creditCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask the warehouse to open credit for your pharmacy. The warehouse sets the term and the conditions, and you agree them off-platform.'**
  String get creditCardDescription;

  /// No description provided for @creditRequestActivationAction.
  ///
  /// In en, this message translates to:
  /// **'Request credit activation'**
  String get creditRequestActivationAction;

  /// No description provided for @creditBadgeNotActivatedSummary.
  ///
  /// In en, this message translates to:
  /// **'Credit not activated'**
  String get creditBadgeNotActivatedSummary;

  /// No description provided for @creditBadgeActive.
  ///
  /// In en, this message translates to:
  /// **'Credit activated'**
  String get creditBadgeActive;

  /// No description provided for @creditBadgeRequested.
  ///
  /// In en, this message translates to:
  /// **'Credit under review'**
  String get creditBadgeRequested;

  /// No description provided for @creditBadgeRejected.
  ///
  /// In en, this message translates to:
  /// **'Credit rejected'**
  String get creditBadgeRejected;

  /// No description provided for @warehouseProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Warehouse products'**
  String get warehouseProductsTitle;

  /// No description provided for @warehouseProductsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String warehouseProductsCount(int count);

  /// No description provided for @discountBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String discountBadgeLabel(String percent);

  /// No description provided for @pricePerPackSuffix.
  ///
  /// In en, this message translates to:
  /// **'per pack'**
  String get pricePerPackSuffix;

  /// No description provided for @currencyPoundShort.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyPoundShort;

  /// No description provided for @warehouseLowStockNote.
  ///
  /// In en, this message translates to:
  /// **'Only {count} packs left'**
  String warehouseLowStockNote(int count);

  /// No description provided for @addToCartAction.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCartAction;

  /// No description provided for @warehouseSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get warehouseSearchEmptyTitle;

  /// No description provided for @warehouseSearchEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No products match your search. Try another word.'**
  String get warehouseSearchEmptyMessage;

  /// No description provided for @creditRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request credit activation'**
  String get creditRequestTitle;

  /// No description provided for @warehouseCoverText.
  ///
  /// In en, this message translates to:
  /// **'{distance} • covers {covers}'**
  String warehouseCoverText(String distance, String covers);

  /// No description provided for @creditNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get creditNotesLabel;

  /// No description provided for @creditNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Write anything that helps review the request'**
  String get creditNotesHint;

  /// No description provided for @creditInfoMessage.
  ///
  /// In en, this message translates to:
  /// **'Your request will be sent to the warehouse with your pharmacy details. The warehouse sets the credit term and conditions, and you agree them off-platform. You can complete the current order in cash until they reply.'**
  String get creditInfoMessage;

  /// No description provided for @sendCreditRequestAction.
  ///
  /// In en, this message translates to:
  /// **'Send activation request'**
  String get sendCreditRequestAction;

  /// No description provided for @backToPaymentAction.
  ///
  /// In en, this message translates to:
  /// **'Back to payment'**
  String get backToPaymentAction;

  /// No description provided for @creditBackToPaymentAction.
  ///
  /// In en, this message translates to:
  /// **'Back to payment'**
  String get creditBackToPaymentAction;

  /// No description provided for @creditBlockedActiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Credit is already activated for your pharmacy with this warehouse, so you do not need to send a new request.'**
  String get creditBlockedActiveMessage;

  /// No description provided for @creditBlockedRequestedMessage.
  ///
  /// In en, this message translates to:
  /// **'A credit activation request was already sent and is waiting for the warehouse reply.'**
  String get creditBlockedRequestedMessage;

  /// No description provided for @creditRequestSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit request sent'**
  String get creditRequestSuccessTitle;

  /// No description provided for @creditRequestSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'We will notify you as soon as the warehouse replies to your request. Until then you can complete the order in cash.'**
  String get creditRequestSuccessMessage;

  /// No description provided for @creditRequestErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Request failed to send'**
  String get creditRequestErrorTitle;

  /// No description provided for @creditRequestErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while sending your request to the warehouse. Try again.'**
  String get creditRequestErrorMessage;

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
