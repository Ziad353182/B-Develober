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
  String get actionClose => 'إغلاق';

  @override
  String get actionLoading => 'جارٍ التحميل';

  @override
  String get stateErrorTitle => 'حدث خطأ ما';

  @override
  String get stateOfflineTitle => 'أنت غير متصل بالإنترنت';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyMessage =>
      'أول ما يوصلك تحديث عن طلباتك، هتلاقيه هنا.';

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
  String get notificationsChannelOrdersName => 'الطلبات';

  @override
  String get notificationsChannelOrdersDescription =>
      'ردود الصيدليات وتحديثات حالة طلباتك';

  @override
  String get notificationsChannelAlertsName => 'تنبيهات النظام';

  @override
  String get notificationsChannelAlertsDescription =>
      'تنبيهات المنصة المهمة لحسابك وطلباتك';
}
