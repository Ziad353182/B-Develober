// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'المريض';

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
  String get errorUnexpected => 'حدث خطأ غير متوقع.';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyMessage =>
      'أول ما يوصلك تحديث عن طلباتك، هتلاقيه هنا.';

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
  String get permissionOpenSettings => 'فتح الإعدادات';

  @override
  String get notificationsStaleMessage =>
      'عرض الإشعارات المحفوظة. تحقق من اتصالك وحاول مرة أخرى.';
}
