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
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyMessage =>
      'أول ما يوصلك تحديث عن طلباتك أو حسابك، هتلاقيه هنا.';

  @override
  String notificationsUnreadLabel(String count) {
    return 'لديك $count إشعارات غير مقروءة';
  }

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
  String get loginPhoneLabel => 'رقم الهاتف';

  @override
  String get loginPhoneHint => '01XXXXXXXXX';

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
  String get demoForgotPasswordPending =>
      'نسخة تجريبية: شاشة استرجاع كلمة المرور غير موجودة في التصميم المعتمد ولم تُنفَّذ بعد.';
}
