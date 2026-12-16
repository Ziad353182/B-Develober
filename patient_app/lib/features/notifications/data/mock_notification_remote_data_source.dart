import 'dart:convert';

import 'package:flutter_notification_kit/flutter_notification_kit.dart';

import '../domain/notification_type_registry.dart';

/// Deterministic in-memory remote with realistic Arabic sample data.
///
/// No randomness and no network: every timestamp derives from the injected
/// clock, which defaults to [seededNow]. This is the implementation the
/// composition root registers until the backend contract exists; swapping
/// it for the real remote is a one-line DI change in the module.
final class MockPatientNotificationRemoteDataSource
    implements NotificationRemoteDataSource {
  MockPatientNotificationRemoteDataSource({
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
        id: 'patient-notif-001',
        title: 'رد الصيدلية على طلبك',
        body: 'ردت الصيدلية على طلب الروشتة الخاص بك. افتح الطلب لمراجعة الرد.',
        type: 'pharmacy_reply',
        relatedId: 'order-101',
        age: const Duration(minutes: 8),
      ),
      seed(
        id: 'patient-notif-002',
        title: 'تحديث حالة طلبك',
        body: 'تغيرت حالة طلبك إلى قيد التجهيز. تابع الطلب لمعرفة الخطوة التالية.',
        type: 'patient_order_status_changed',
        relatedId: 'order-101',
        age: const Duration(hours: 1, minutes: 5),
      ),
      seed(
        id: 'patient-notif-003',
        title: 'رد الصيدلية على تعديل طلبك',
        body: 'ردت الصيدلية على تعديل طلبك السابق. راجع التفاصيل داخل الطلب.',
        type: 'pharmacy_reply',
        relatedId: 'order-102',
        age: const Duration(days: 1),
        isRead: true,
      ),
      seed(
        id: 'patient-notif-004',
        title: 'تنبيه من المنصة',
        body: 'لديك رسالة جديدة من فريق المنصة بخصوص طلباتك الأخيرة.',
        type: 'patient_system_alert',
        age: const Duration(days: 2),
        isRead: true,
      ),
    ];
  }
}
