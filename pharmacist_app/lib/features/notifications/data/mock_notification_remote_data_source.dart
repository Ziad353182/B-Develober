import 'dart:convert';

import 'package:flutter_notification_kit/flutter_notification_kit.dart';

import '../domain/notification_type_registry.dart';

/// Deterministic in-memory remote with realistic Arabic sample data.
///
/// No randomness and no network: every timestamp derives from the injected
/// clock, which defaults to [seededNow]. This is the implementation the
/// composition root registers until the backend contract exists; swapping
/// it for the real remote is a one-line DI change in the module.
final class MockPharmacistNotificationRemoteDataSource
    implements NotificationRemoteDataSource {
  MockPharmacistNotificationRemoteDataSource({
    this.simulateFailure = false,
    DateTime Function()? clock,
  }) : _clock = clock ?? _defaultClock;

  static DateTime _defaultClock() => seededNow;

  /// Fixed reference instant all seeded items are relative to.
  static final DateTime seededNow = DateTime.utc(2026, 12, 14, 10);

  /// When true, every fetch fails. Test seam for the cache fallback.
  final bool simulateFailure;

  final DateTime Function() _clock;

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    if (simulateFailure) {
      throw const NotificationFetchException(
        'Simulated notification fetch failure.',
        statusCode: 503,
      );
    }

    return _seedNotifications(_clock());
  }

  List<AppNotification> _seedNotifications(DateTime now) {
    AppNotification seed({
      required String id,
      required String title,
      required String body,
      required String type,
      required Duration age,
      String? relatedId,
      bool isRead = false,
    }) {
      final route = NotificationTypeRegistry.routeFor(
        type: type,
        relatedId: relatedId,
      );

      return AppNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        relatedId: relatedId,
        isRead: isRead,
        createdAt: now.subtract(age),
        payload: route == null
            ? null
            : jsonEncode(<String, Object?>{'route': route}),
      );
    }

    return <AppNotification>[
      seed(
        id: 'pharm-notif-001',
        title: 'طلب روشتة جديد',
        body: 'وصلك طلب روشتة جديد من مريض. راجع الروشتة ورد في الوقت المتاح.',
        type: 'order_confirmed',
        relatedId: 'req-001',
        age: const Duration(minutes: 5),
      ),
      seed(
        id: 'pharm-notif-002',
        title: 'تغير سعر منتج في السلة',
        body: 'سعر أحد المنتجات في سلة طلب تغير منذ إرسال العرض.',
        type: 'cart_price_changed',
        relatedId: 'req-002',
        age: const Duration(minutes: 42),
      ),
      seed(
        id: 'pharm-notif-003',
        title: 'رد المريض على العرض',
        body: 'اختار المريض صيدليتك. افتح الطلب لاستكمال التجهيز.',
        type: 'order_status_changed',
        relatedId: 'req-002',
        age: const Duration(hours: 1, minutes: 15),
      ),
      seed(
        id: 'pharm-notif-004',
        title: 'منتج عاد للتوفر',
        body: 'منتج كنت تتابعه عاد متوفرًا في المخزن من جديد.',
        type: 'product_back_in_stock',
        relatedId: 'prod-104',
        age: const Duration(hours: 3),
        isRead: true,
      ),
      seed(
        id: 'pharm-notif-005',
        title: 'حالة الحساب',
        body: 'تم تحديث حالة حساب صيدليتك. راجع صفحة الحساب للتفاصيل.',
        type: 'account_status',
        age: const Duration(days: 1, hours: 2),
        isRead: true,
      ),
      seed(
        id: 'pharm-notif-006',
        title: 'تنبيه من الإدارة',
        body: 'لديك رسالة جديدة من فريق المنصة بخصوص طلباتك الأخيرة.',
        type: 'system_alert',
        age: const Duration(days: 2),
        isRead: true,
      ),
    ];
  }
}
