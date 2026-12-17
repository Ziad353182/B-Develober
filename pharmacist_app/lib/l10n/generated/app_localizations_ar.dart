// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'الصيدلي';

  @override
  String get errorNetwork =>
      'لا يوجد اتصال بالإنترنت. تحقق من الشبكة ثم حاول مرة أخرى.';

  @override
  String get errorTimeout =>
      'الاتصال يستغرق وقتًا طويلًا. يرجى المحاولة مرة أخرى.';

  @override
  String get errorServer => 'حدث خطأ لدينا. يرجى المحاولة لاحقًا.';

  @override
  String get errorUnauthorized => 'انتهت الجلسة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorForbidden => 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';

  @override
  String get errorValidation => 'يرجى مراجعة البيانات المُدخلة.';

  @override
  String get errorStorage => 'تعذّر حفظ البيانات على هذا الجهاز.';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع.';

  @override
  String get stateEmptyTitle => 'لا توجد بيانات بعد';

  @override
  String get stateErrorTitle => 'حدث خطأ ما';

  @override
  String get stateOfflineTitle => 'أنت غير متصل بالإنترنت';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionConfirm => 'تأكيد';

  @override
  String get actionOk => 'حسنًا';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get actionClear => 'مسح';

  @override
  String get actionSearch => 'بحث';

  @override
  String get actionShowPassword => 'إظهار كلمة المرور';

  @override
  String get actionHidePassword => 'إخفاء كلمة المرور';

  @override
  String get actionSelect => 'اختر';

  @override
  String get actionLoading => 'جارٍ التحميل';

  @override
  String get validationRequired => 'هذا الحقل مطلوب.';

  @override
  String get validationPhone => 'أدخل رقم هاتف محمول صحيحًا، مثل ٠١٠١٢٣٤٥٦٧٨.';

  @override
  String get validationEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String validationPasswordLength(int count) {
    return 'يجب ألا تقل كلمة المرور عن $count أحرف.';
  }

  @override
  String get validationPasswordMatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get validationNumber => 'أدخل رقمًا صحيحًا.';

  @override
  String validationMinimum(int value) {
    return 'يجب ألا تقل القيمة عن $value.';
  }

  @override
  String validationMaximum(int value) {
    return 'يجب ألا تزيد القيمة عن $value.';
  }

  @override
  String validationMinLength(int count) {
    return 'أدخل $count أحرف على الأقل.';
  }

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get updateRequiredTitle => 'التحديث مطلوب';

  @override
  String get updateRequiredMessage =>
      'هذا الإصدار لم يعد مدعومًا. حدّث التطبيق للمتابعة.';

  @override
  String get updateAvailableMessage => 'يتوفر إصدار جديد من التطبيق.';

  @override
  String get permissionDeniedTitle => 'الإذن مطلوب';

  @override
  String get permissionOpenSettings => 'فتح الإعدادات';

  @override
  String get imageUnavailable => 'تعذّر عرض الصورة';

  @override
  String get routeNotFoundTitle => 'الصفحة غير موجودة';

  @override
  String get routeNotFoundMessage =>
      'هذا الرابط لا يفتح أي شيء في التطبيق. قد يكون قديماً.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCart => 'السلة';

  @override
  String get navPrescriptionRequest => 'طلب روشتة';

  @override
  String get navAccount => 'حسابي';

  @override
  String get requestsTitle => 'طلبات روشتة';

  @override
  String get requestFilterAll => 'الكل';

  @override
  String get requestFilterNew => 'جديدة';

  @override
  String get requestFilterDelivered => 'تم التسليم';

  @override
  String get requestFilterCancelled => 'ملغي';

  @override
  String get requestReviewPrescription => 'راجع الروشتة';

  @override
  String requestNumberLabel(String number) {
    return 'طلب دواء $number';
  }

  @override
  String requestAreaAndDistance(String area, String distance) {
    return '$area · يبعد $distance';
  }

  @override
  String requestMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      many: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة واحدة',
      zero: 'منذ لحظات',
    );
    return '$_temp0';
  }

  @override
  String requestHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      many: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String requestDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      many: 'منذ $count يوم',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String requestCountdownBadge(String remaining) {
    return 'متبقي $remaining د';
  }

  @override
  String get requestResponseExpired => 'انتهى وقت الرد';

  @override
  String get requestsEmptyTitle => 'لم يتم ارسال طلبات بعد!';

  @override
  String get requestsEmptyMessage =>
      'أول ما مريض يبعتلك روشتة، هتلاقي طلبه هنا.';

  @override
  String get requestDistanceMetre => 'متر';

  @override
  String get requestDistanceKilometre => 'كم';

  @override
  String get requestDetailsTitle => 'تفاصيل الطلب';

  @override
  String get attachedPrescriptionTitle => 'الروشتة المرفقة';

  @override
  String get attachedPrescriptionHint =>
      'راجع الروشتة يدويًا ثم حدّد توفر كل دواء وسعره.';

  @override
  String get patientNotesTitle => 'ملاحظات المريض';

  @override
  String get availabilityTitle => 'توفر السلع';

  @override
  String get availabilityFull => 'متوفر';

  @override
  String get availabilityPartial => 'جزئي';

  @override
  String get availabilityUnavailable => 'غير متوفر';

  @override
  String get prescriptionPriceLabel => 'سعر الروشتة';

  @override
  String get prescriptionPriceHint => 'السعر بالجنية المصري';

  @override
  String get pharmacistNotesLabel => 'ملاحظات الصيدلي';

  @override
  String get pharmacistNotesHint =>
      'اكتب ملاحظة للمريض في حالة توفر بديل او توضيح';

  @override
  String get sendOfferAction => 'ارسال العرض';

  @override
  String get availabilityRequiredMessage => 'اختر توفر السلع أولًا.';

  @override
  String get priceRequiredMessage => 'السعر مطلوب عند توفر الروشتة كاملة.';

  @override
  String get pricePositiveMessage => 'أدخل سعرًا أكبر من صفر.';

  @override
  String get priceNotAllowedMessage => 'السعر يظهر فقط عند توفر الروشتة كاملة.';

  @override
  String get sendSuccessTitle => 'تم إرسال ردك';

  @override
  String get sendSuccessMessage =>
      'في انتظار اختيار المريض. إذا اختار صيدليتك ستصلك بياناته وروشتته وعنوانه.';

  @override
  String get viewRequestAction => 'عرض الطلب';

  @override
  String get backToOffersAction => 'العودة للعروض';

  @override
  String get sendFailureTitle => 'فشل ارسال الرد';

  @override
  String get sendFailureMessage =>
      'حصلت مشكلة واحنا بنبعت ردك. جرب تاني، وهتكمل من حيث وقفت.';

  @override
  String get retrySendAction => 'اعادة المحاولة';

  @override
  String get orderStatusTitle => 'حالة الطلب';

  @override
  String get orderStatusChosen => 'تم الاختيار';

  @override
  String get orderStatusPreparing => 'قيد التجهيز';

  @override
  String get orderStatusReady => 'جاهز للاستلام';

  @override
  String get orderStatusDelivered => 'تم التسليم';

  @override
  String orderTodayAt(String time) {
    return 'اليوم، $time';
  }

  @override
  String get orderSummaryTitle => 'ملخص الطلب';

  @override
  String get onePrescriptionImage => 'صورة واحدة';

  @override
  String get viewPrescriptionAction => 'عرض الروشتة';

  @override
  String get notesTitle => 'ملاحظات';

  @override
  String get noNotesText => 'لا يوجد';

  @override
  String get patientInfoTitle => 'بيانات المريض';

  @override
  String get patientNameLabel => 'الاسم';

  @override
  String get patientPhoneLabel => 'رقم الهاتف';

  @override
  String get patientAddressLabel => 'العنوان';

  @override
  String get openOnMapAction => 'فتح علي الخريطة';

  @override
  String get contactHiddenMessage =>
      'بيانات المريض تظهر بعد اختيار المريض لصيدليتك.';

  @override
  String get chatOpenTooltip => 'محادثة المريض';

  @override
  String chatTitle(String name) {
    return 'محادثة $name';
  }

  @override
  String get chatToday => 'اليوم';

  @override
  String get chatInputHint => 'اكتب رسالتك...';

  @override
  String get chatSendTooltip => 'إرسال الرسالة';

  @override
  String get warehouseSearchHint => 'ابحث عن دواء';

  @override
  String get creditCardTitle => 'الشراء الآجل';

  @override
  String get creditNotActivatedForPharmacy => 'غير مفعّل لصيدليتك';

  @override
  String get creditCardDescription =>
      'اطلب من المخزن فتح الآجل لصيدليتك، المخزن هو اللي يحدد المدة والشروط، وبتتفقوا عليها خارج المنصة.';

  @override
  String get creditRequestActivationAction => 'طلب تفعيل الآجل';

  @override
  String get creditBadgeNotActivatedSummary => 'الآجل غير مفعّل';

  @override
  String get creditBadgeActive => 'الآجل مفعّل';

  @override
  String get creditBadgeRequested => 'الآجل قيد المراجعة';

  @override
  String get creditBadgeRejected => 'الآجل مرفوض';

  @override
  String get warehouseProductsTitle => 'منتجات المخزن';

  @override
  String warehouseProductsCount(int count) {
    return '$count منتج';
  }

  @override
  String discountBadgeLabel(String percent) {
    return 'خصم $percent%';
  }

  @override
  String get pricePerPackSuffix => 'للعلبة';

  @override
  String get currencyPoundShort => 'ج.م';

  @override
  String warehouseLowStockNote(int count) {
    return 'متبقي $count عبوة';
  }

  @override
  String get addToCartAction => 'أضف للسلة';

  @override
  String get warehouseSearchEmptyTitle => 'لا توجد نتائج مطابقة';

  @override
  String get warehouseSearchEmptyMessage =>
      'لا توجد منتجات مطابقة لبحثك. جرّب كلمة أخرى.';

  @override
  String get creditRequestTitle => 'طلب تفعيل الآجل';

  @override
  String warehouseCoverText(String distance, String covers) {
    return '$distance • يغطي $covers';
  }

  @override
  String get creditNotesLabel => 'ملاحظات (اختياري)';

  @override
  String get creditNotesHint => 'اكتب أي معلومة تساعد في مراجعة الطلب';

  @override
  String get creditInfoMessage =>
      'هيتبعت طلبك مع بيانات صيدليتك للمخزن. المخزن هو اللي يحدد مدة الآجل وشروطه، وبتتفقوا عليها خارج المنصة. تقدر تكمل الطلب الحالي نقدًا لحد ما يرد.';

  @override
  String get sendCreditRequestAction => 'إرسال طلب التفعيل';

  @override
  String get backToPaymentAction => 'رجوع للدفع';

  @override
  String get creditBackToPaymentAction => 'العودة للدفع';

  @override
  String get creditBlockedActiveMessage =>
      'الآجل مفعّل لصيدليتك مع هذا المخزن بالفعل، فلا تحتاج لإرسال طلب جديد.';

  @override
  String get creditBlockedRequestedMessage =>
      'تم إرسال طلب تفعيل الآجل بالفعل، وفي انتظار رد المخزن.';

  @override
  String get creditRequestSuccessTitle => 'تم إرسال طلب الشراء الآجل';

  @override
  String get creditRequestSuccessMessage =>
      'هنبلغك أول ما المخزن يرد على طلبك، لحد وقتها تقدر تكمل الطلب نقدًا.';

  @override
  String get creditRequestErrorTitle => 'فشل ارسال الطلب';

  @override
  String get creditRequestErrorMessage =>
      'حصلت مشكلة أثناء إرسال طلبك للمخزن. جرّب تاني.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyMessage =>
      'أول ما يوصلك تحديث عن طلباتك أو حسابك، هتلاقيه هنا.';

  @override
  String get notificationsFilterAll => 'الكل';

  @override
  String get notificationsFilterUnread => 'غير المقروء';

  @override
  String get notificationsFilterRead => 'المقروء';

  @override
  String get notificationsFilterLabel => 'فلترة الإشعارات';

  @override
  String get notificationsEmptyUnreadTitle => 'لا توجد إشعارات غير مقروءة';

  @override
  String get notificationsEmptyUnreadMessage =>
      'قرأت كل الإشعارات. أي تحديث جديد هيظهر هنا.';

  @override
  String get notificationsEmptyReadTitle => 'لا توجد إشعارات مقروءة';

  @override
  String get notificationsEmptyReadMessage =>
      'الإشعارات اللي تفتحها هتظهر هنا.';

  @override
  String get notificationsPermissionTitle => 'إشعارات التطبيق';

  @override
  String get notificationsPermissionMessage =>
      'فعّل إشعارات التطبيق لتصلك تحديثات الطلبات والرسائل المهمة في وقتها.';

  @override
  String get notificationsPermissionAction => 'تفعيل الإشعارات';

  @override
  String get notificationsStaleMessage =>
      'عرض الإشعارات المحفوظة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get notificationsLoadErrorMessage =>
      'تعذّر تحميل الإشعارات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get notificationsMarkReadErrorMessage =>
      'تعذّر تحديد الإشعار كمقروء. حاول مرة أخرى.';

  @override
  String get notificationsSkeletonBody =>
      'وصلتك رسالة جديدة الآن. افتحها لقراءة التفاصيل كاملة والرد عليها في الوقت المتاح.';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsYesterday => 'أمس';

  @override
  String get notificationsJustNow => 'الآن';

  @override
  String get notificationsUnreadMarker => 'غير مقروء';

  @override
  String notificationsMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      many: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
      zero: 'الآن',
    );
    return '$_temp0';
  }

  @override
  String notificationsHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      many: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String notificationsDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      many: 'منذ $count يوم',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String get registrationTitle => 'تسجيل صيدلية جديدة';

  @override
  String get registrationSubtitle =>
      'أدخل بيانات الصيدلية. سيتم مراجعتها من الإدارة قبل تفعيل البحث والشراء.';

  @override
  String get registrationPharmacyNameLabel => 'اسم الصيدلية';

  @override
  String get registrationPharmacyNameHint => 'اسم الصيدلية كما في الترخيص';

  @override
  String get registrationPharmacistNameLabel => 'اسم الصيدلي المسؤول';

  @override
  String get registrationPharmacistNameHint => 'الاسم بالكامل';

  @override
  String get registrationPhoneLabel => 'رقم الهاتف';

  @override
  String get registrationPhoneHint => '01XXXXXXXXX';

  @override
  String get registrationLicenceNumberLabel => 'رقم الترخيص';

  @override
  String get registrationLicenceNumberHint => 'رقم ترخيص مزاولة المهنة';

  @override
  String get registrationLicenceUploadTitle => 'ارفع صورة الترخيص';

  @override
  String get registrationLicenceUploadFormats => 'JPG أو PNG أو PDF';

  @override
  String get registrationLicenceUploadChange => 'تغيير الملف';

  @override
  String get registrationLicenceUploadSelected => 'تم إرفاق الترخيص';

  @override
  String get registrationLocationLabel => 'موقع الصيدلية';

  @override
  String get registrationLocationTitle => 'حدد موقع الصيدلية على الخريطة';

  @override
  String get registrationLocationSubtitle =>
      'يُستخدم لتحديد المخازن التي تغطي منطقتك';

  @override
  String get registrationPasswordLabel => 'كلمة المرور';

  @override
  String get registrationPasswordHint => '8 أحرف على الأقل';

  @override
  String get registrationTermsAgreement =>
      'أوافق على الشروط والأحكام وسياسة الخصوصية';

  @override
  String get registrationSubmit => 'إرسال للمراجعة';

  @override
  String get registrationHaveAccount => 'لديك حساب؟';

  @override
  String get registrationSignIn => 'تسجيل الدخول';

  @override
  String get registrationSubmitFailedTitle => 'تعذّر إرسال الطلب';

  @override
  String get registrationUnderReviewPill => 'قيد المراجعة';

  @override
  String get registrationUnderReviewTitle => 'طلبك قيد المراجعة';

  @override
  String get registrationUnderReviewMessage =>
      'تم استلام بياناتك بنجاح , تقوم الادارة بمراجعة حسابك وسيتم اشعارك بالموافقة';

  @override
  String get registrationUnderReviewIllustration =>
      'مستند تتم مراجعته بعدسة مكبّرة';

  @override
  String get registrationRejectedPill => 'يحتاج تعديل';

  @override
  String get registrationRejectedTitle => 'لم تتم الموافقة على الطلب';

  @override
  String get registrationRejectedMessage =>
      'راجع ملاحظات الإدارة أدناه، ثم عدّل البيانات وأعد الإرسال.';

  @override
  String get registrationRejectedIllustration => 'مستند مرفوض';

  @override
  String get registrationAdminNotesTitle => 'ملاحظات الإدارة';

  @override
  String get registrationEditDetails => 'تعديل البيانات';

  @override
  String get demoMapScreenPending =>
      'نسخة تجريبية: شاشة الخريطة لم تُنفَّذ بعد، فلن يُرفق أي موقع.';

  @override
  String get loginTitle => 'أهلاً بعودتك يا دكتور';

  @override
  String get loginSubtitle =>
      'سجل الدخول لحساب الصيدلية لمتابعة الطلبات والعروض';

  @override
  String get loginPhoneLabel => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get loginPhoneHint => 'اكتب بريدك أو رقم هاتفك';

  @override
  String get loginPasswordLabel => 'كلمة المرور';

  @override
  String get loginPasswordHint => 'أدخل كلمة المرور';

  @override
  String get loginForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get loginSubmit => 'تسجيل الدخول';

  @override
  String get loginNoAccount => 'ليس لديك حساب؟';

  @override
  String get loginRegisterPharmacy => 'سجّل صيدليتك';

  @override
  String get loginFailedTitle => 'تعذّر تسجيل الدخول';

  @override
  String get loginSuccessPill => 'تم تسجيل الدخول';

  @override
  String get loginSuccessTitle => 'أهلاً بك';

  @override
  String get loginSuccessMessage =>
      'تم تسجيل الدخول بنجاح. الشاشة الرئيسية لم تُنفَّذ بعد في هذه النسخة.';

  @override
  String get loginSuccessIllustration => 'علامة صح داخل دائرة';

  @override
  String get authRecoveryTitle => 'نسيت كلمة المرور؟';

  @override
  String get authRecoverySubtitle =>
      'اكتب رقم هاتف الصيدلية وهنبدأ معاك خطوات استعادة الحساب.';

  @override
  String get authRecoverySubmit => 'إرسال الطلب';

  @override
  String get authRecoveryRemembered => 'فاكر كلمة المرور؟';

  @override
  String get authRecoveryBackToSignIn => 'ارجع لتسجيل الدخول';

  @override
  String get authRecoveryFailedTitle => 'تعذّر إرسال الطلب';

  @override
  String get authRecoverySentPill => 'تم الاستلام';

  @override
  String get authRecoverySentTitle => 'استلمنا طلبك';

  @override
  String authRecoverySentMessage(String phone) {
    return 'وصلنا طلب استعادة الحساب المسجّل برقم $phone. هنتواصل معاك بخطوات تغيير كلمة المرور.';
  }

  @override
  String get authRecoverySentIllustration =>
      'رسمة توضح استلام طلب استعادة كلمة المرور';

  @override
  String get notificationsChannelOrdersName => 'الطلبات';

  @override
  String get notificationsChannelOrdersDescription =>
      'تحديثات طلبات الروشتات والردود';

  @override
  String get notificationsChannelOffersName => 'العروض والأسعار';

  @override
  String get notificationsChannelOffersDescription =>
      'تغيرات الأسعار والمنتجات المتاحة والعروض';

  @override
  String get notificationsChannelAlertsName => 'تنبيهات الحساب';

  @override
  String get notificationsChannelAlertsDescription =>
      'حالة الحساب وتنبيهات النظام';
}
