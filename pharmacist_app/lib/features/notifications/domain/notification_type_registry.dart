import 'package:flutter_notification_kit/flutter_notification_kit.dart';

/// The pharmacist app's notification types, channels and provisional routes.
///
/// One file owns the whole mapping so a backend type string cannot drift
/// between the channel it is shown on and the screen its tap opens. Routes
/// are provisional until the backend contract lands: they point at screens
/// that exist today, and [routeFor] returns null for anything it cannot
/// validate, so an unknown type can never navigate anywhere.
abstract final class NotificationTypeRegistry {
  static const String ordersChannelId = 'pharmacist_orders';
  static const String offersChannelId = 'pharmacist_offers';
  static const String alertsChannelId = 'pharmacist_alerts';

  static const Set<String> knownTypes = <String>{
    'account_status',
    'order_confirmed',
    'order_rejected',
    'order_quantities_updated',
    'order_status_changed',
    'cart_price_changed',
    'product_back_in_stock',
    'promotion',
    'dispute_reply',
    'system_alert',
  };

  static const Map<String, String> channelByType = <String, String>{
    'account_status': alertsChannelId,
    'order_confirmed': ordersChannelId,
    'order_rejected': ordersChannelId,
    'order_quantities_updated': ordersChannelId,
    'order_status_changed': ordersChannelId,
    'cart_price_changed': offersChannelId,
    'product_back_in_stock': offersChannelId,
    'promotion': offersChannelId,
    'dispute_reply': ordersChannelId,
    'system_alert': alertsChannelId,
  };

  static const List<NotificationChannelConfig> channels =
      <NotificationChannelConfig>[
        NotificationChannelConfig(
          id: ordersChannelId,
          name: 'الطلبات',
          description: 'تحديثات طلبات الروشتات والردود',
          importance: NotificationImportance.high,
        ),
        NotificationChannelConfig(
          id: offersChannelId,
          name: 'العروض والأسعار',
          description: 'تغيرات الأسعار والمنتجات المتاحة والعروض',
        ),
        NotificationChannelConfig(
          id: alertsChannelId,
          name: 'تنبيهات الحساب',
          description: 'حالة الحساب وتنبيهات النظام',
          importance: NotificationImportance.high,
        ),
      ];

  /// Builds the kit configuration for this app.
  ///
  /// Scheduling stays disabled (the backend owns timing), retention defaults
  /// to 30 days and stays configurable through [retention].
  static NotificationKitConfig kitConfig({
    Duration retention = NotificationKitConfig.defaultCacheMaxAge,
  }) => NotificationKitConfig(
    androidIcon: 'ic_launcher',
    channels: channels,
    defaultChannelId: ordersChannelId,
    schedulingEnabled: false,
    channelByType: channelByType,
    knownTypes: knownTypes,
    cacheMaxAge: retention,
  );

  static bool isKnownType(String type) => knownTypes.contains(type);

  /// The provisional in-app route for [type], or null when the type is
  /// unknown or [relatedId] is not a single safe path segment.
  static String? routeFor({required String type, String? relatedId}) {
    if (!isKnownType(type)) {
      return null;
    }
    if (relatedId != null && !_isSafeSegment(relatedId)) {
      return null;
    }

    final route = switch (type) {
      'account_status' => '/account',
      'cart_price_changed' || 'product_back_in_stock' => '/cart',
      'promotion' || 'system_alert' => '/home',
      'dispute_reply' =>
        relatedId == null ? '/requests' : '/requests/$relatedId/chosen-order',
      _ => relatedId == null ? '/requests' : '/requests/$relatedId',
    };

    return _isAllowedRoute(route) ? route : null;
  }

  static bool _isSafeSegment(String value) =>
      value.isNotEmpty &&
      !value.contains('/') &&
      !value.contains('?') &&
      !value.contains('#') &&
      !value.contains(' ') &&
      value != '.' &&
      value != '..';

  static bool _isAllowedRoute(String route) =>
      route == '/requests' ||
      route.startsWith('/requests/') ||
      route == '/cart' ||
      route == '/home' ||
      route == '/account';
}
