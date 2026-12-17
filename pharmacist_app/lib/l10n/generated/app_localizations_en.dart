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
  String get navHome => 'Home';

  @override
  String get navCart => 'Cart';

  @override
  String get navPrescriptionRequest => 'Prescription request';

  @override
  String get navAccount => 'Account';

  @override
  String get requestsTitle => 'Prescription requests';

  @override
  String get requestFilterAll => 'All';

  @override
  String get requestFilterNew => 'New';

  @override
  String get requestFilterDelivered => 'Delivered';

  @override
  String get requestFilterCancelled => 'Cancelled';

  @override
  String get requestReviewPrescription => 'Review prescription';

  @override
  String requestNumberLabel(String number) {
    return 'Medicine request $number';
  }

  @override
  String requestAreaAndDistance(String area, String distance) {
    return '$area · $distance away';
  }

  @override
  String requestMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
      zero: 'Just now',
    );
    return '$_temp0';
  }

  @override
  String requestHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String requestDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String requestCountdownBadge(String remaining) {
    return '$remaining min left';
  }

  @override
  String get requestResponseExpired => 'Response window closed';

  @override
  String get requestsEmptyTitle => 'No requests yet!';

  @override
  String get requestsEmptyMessage =>
      'When a patient sends you a prescription, you will find the request here.';

  @override
  String get requestDistanceMetre => 'm';

  @override
  String get requestDistanceKilometre => 'km';

  @override
  String get requestDetailsTitle => 'Request details';

  @override
  String get attachedPrescriptionTitle => 'Attached prescription';

  @override
  String get attachedPrescriptionHint =>
      'Review the prescription manually, then set each medicine availability and price.';

  @override
  String get patientNotesTitle => 'Patient notes';

  @override
  String get availabilityTitle => 'Item availability';

  @override
  String get availabilityFull => 'Available';

  @override
  String get availabilityPartial => 'Partial';

  @override
  String get availabilityUnavailable => 'Unavailable';

  @override
  String get prescriptionPriceLabel => 'Prescription price';

  @override
  String get prescriptionPriceHint => 'Price in Egyptian pounds';

  @override
  String get pharmacistNotesLabel => 'Pharmacist notes';

  @override
  String get pharmacistNotesHint =>
      'Write a note to the patient when an alternative or clarification is available';

  @override
  String get sendOfferAction => 'Send offer';

  @override
  String get availabilityRequiredMessage =>
      'Choose the item availability first.';

  @override
  String get priceRequiredMessage =>
      'A price is required when the full prescription is available.';

  @override
  String get pricePositiveMessage => 'Enter a price greater than zero.';

  @override
  String get priceNotAllowedMessage =>
      'A price is shown only when the full prescription is available.';

  @override
  String get sendSuccessTitle => 'Your reply was sent';

  @override
  String get sendSuccessMessage =>
      'Waiting for the patient to choose. If they pick your pharmacy, you will receive their details, prescription and address.';

  @override
  String get viewRequestAction => 'View request';

  @override
  String get backToOffersAction => 'Back to offers';

  @override
  String get sendFailureTitle => 'Sending failed';

  @override
  String get sendFailureMessage =>
      'Something went wrong while sending your reply. Try again and you will continue where you stopped.';

  @override
  String get retrySendAction => 'Try again';

  @override
  String get orderStatusTitle => 'Order status';

  @override
  String get orderStatusChosen => 'Chosen';

  @override
  String get orderStatusPreparing => 'Preparing';

  @override
  String get orderStatusReady => 'Ready for pickup';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String orderTodayAt(String time) {
    return 'Today, $time';
  }

  @override
  String get orderSummaryTitle => 'Order summary';

  @override
  String get onePrescriptionImage => 'One image';

  @override
  String get viewPrescriptionAction => 'View prescription';

  @override
  String get notesTitle => 'Notes';

  @override
  String get noNotesText => 'None';

  @override
  String get patientInfoTitle => 'Patient details';

  @override
  String get patientNameLabel => 'Name';

  @override
  String get patientPhoneLabel => 'Phone number';

  @override
  String get patientAddressLabel => 'Address';

  @override
  String get openOnMapAction => 'Open on map';

  @override
  String get contactHiddenMessage =>
      'Patient details appear after the patient chooses your pharmacy.';

  @override
  String get chatOpenTooltip => 'Patient chat';

  @override
  String chatTitle(String name) {
    return 'Chat with $name';
  }

  @override
  String get chatToday => 'Today';

  @override
  String get chatInputHint => 'Write your message...';

  @override
  String get chatSendTooltip => 'Send message';

  @override
  String get warehouseSearchHint => 'Search for a medicine';

  @override
  String get creditCardTitle => 'Credit purchase';

  @override
  String get creditNotActivatedForPharmacy => 'Not activated for your pharmacy';

  @override
  String get creditCardDescription =>
      'Ask the warehouse to open credit for your pharmacy. The warehouse sets the term and the conditions, and you agree them off-platform.';

  @override
  String get creditRequestActivationAction => 'Request credit activation';

  @override
  String get creditBadgeNotActivatedSummary => 'Credit not activated';

  @override
  String get creditBadgeActive => 'Credit activated';

  @override
  String get creditBadgeRequested => 'Credit under review';

  @override
  String get creditBadgeRejected => 'Credit rejected';

  @override
  String get warehouseProductsTitle => 'Warehouse products';

  @override
  String warehouseProductsCount(int count) {
    return '$count products';
  }

  @override
  String discountBadgeLabel(String percent) {
    return '$percent% off';
  }

  @override
  String get pricePerPackSuffix => 'per pack';

  @override
  String get currencyPoundShort => 'EGP';

  @override
  String warehouseLowStockNote(int count) {
    return 'Only $count packs left';
  }

  @override
  String get addToCartAction => 'Add to cart';

  @override
  String get warehouseSearchEmptyTitle => 'No matching results';

  @override
  String get warehouseSearchEmptyMessage =>
      'No products match your search. Try another word.';

  @override
  String get creditRequestTitle => 'Request credit activation';

  @override
  String warehouseCoverText(String distance, String covers) {
    return '$distance • covers $covers';
  }

  @override
  String get creditNotesLabel => 'Notes (optional)';

  @override
  String get creditNotesHint => 'Write anything that helps review the request';

  @override
  String get creditInfoMessage =>
      'Your request will be sent to the warehouse with your pharmacy details. The warehouse sets the credit term and conditions, and you agree them off-platform. You can complete the current order in cash until they reply.';

  @override
  String get sendCreditRequestAction => 'Send activation request';

  @override
  String get backToPaymentAction => 'Back to payment';

  @override
  String get creditBackToPaymentAction => 'Back to payment';

  @override
  String get creditBlockedActiveMessage =>
      'Credit is already activated for your pharmacy with this warehouse, so you do not need to send a new request.';

  @override
  String get creditBlockedRequestedMessage =>
      'A credit activation request was already sent and is waiting for the warehouse reply.';

  @override
  String get creditRequestSuccessTitle => 'Credit request sent';

  @override
  String get creditRequestSuccessMessage =>
      'We will notify you as soon as the warehouse replies to your request. Until then you can complete the order in cash.';

  @override
  String get creditRequestErrorTitle => 'Request failed to send';

  @override
  String get creditRequestErrorMessage =>
      'Something went wrong while sending your request to the warehouse. Try again.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyMessage =>
      'Updates about your orders or account will appear here.';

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
  String get notificationsPermissionTitle => 'App notifications';

  @override
  String get notificationsPermissionMessage =>
      'Turn on app notifications so order updates and important messages reach you in time.';

  @override
  String get notificationsPermissionAction => 'Turn on notifications';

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
  String get loginPhoneLabel => 'Email or phone number';

  @override
  String get loginPhoneHint => 'Enter your email or phone number';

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
  String get authRecoveryTitle => 'Forgot your password?';

  @override
  String get authRecoverySubtitle =>
      'Enter the pharmacy\'s phone number and we\'ll start recovering your account.';

  @override
  String get authRecoverySubmit => 'Send request';

  @override
  String get authRecoveryRemembered => 'Remembered it?';

  @override
  String get authRecoveryBackToSignIn => 'Back to sign in';

  @override
  String get authRecoveryFailedTitle => 'Couldn\'t send the request';

  @override
  String get authRecoverySentPill => 'Received';

  @override
  String get authRecoverySentTitle => 'We have your request';

  @override
  String authRecoverySentMessage(String phone) {
    return 'We received a recovery request for the account registered to $phone. We will contact you with the steps to change your password.';
  }

  @override
  String get authRecoverySentIllustration =>
      'An illustration showing a password recovery request was received';

  @override
  String get notificationsChannelOrdersName => 'Orders';

  @override
  String get notificationsChannelOrdersDescription =>
      'Prescription request updates and replies';

  @override
  String get notificationsChannelOffersName => 'Offers & prices';

  @override
  String get notificationsChannelOffersDescription =>
      'Price changes, available products and offers';

  @override
  String get notificationsChannelAlertsName => 'Account alerts';

  @override
  String get notificationsChannelAlertsDescription =>
      'Account status and system alerts';
}
