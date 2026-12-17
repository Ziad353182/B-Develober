import 'dart:ui';

import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patient_app/features/notifications/domain/notification_type_registry.dart';

void main() {
  group('NotificationTypeRegistry', () {
    test('knows exactly the three patient types', () {
      const expected = <String>{
        'pharmacy_reply',
        'patient_order_status_changed',
        'patient_system_alert',
      };

      expect(NotificationTypeRegistry.knownTypes, expected);
    });

    test('does not leak pharmacist types into the patient app', () {
      for (final type in const <String>[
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
      ]) {
        expect(NotificationTypeRegistry.isKnownType(type), isFalse);
        expect(
          NotificationTypeRegistry.routeFor(type: type, relatedId: 'order-001'),
          isNull,
        );
      }
    });

    test('maps every known type to a configured channel', () {
      final config = NotificationTypeRegistry.kitConfig();

      for (final type in NotificationTypeRegistry.knownTypes) {
        final channelId = NotificationTypeRegistry.channelByType[type];
        expect(channelId, isNotNull, reason: type);
        expect(config.channelById(channelId!), isNotNull, reason: type);
      }
    });

    test('builds a kit config that passes validation', () {
      final config = NotificationTypeRegistry.kitConfig();

      expect(config.validate, returnsNormally);
      expect(config.schedulingEnabled, isFalse);
      expect(config.cacheMaxAge, const Duration(days: 30));
      expect(config.knownTypes, NotificationTypeRegistry.knownTypes);
      for (final channel in config.channels) {
        expect(
          channel.visibility,
          NotificationLockScreenVisibility.private,
          reason: channel.id,
        );
      }
    });

    test('channel text follows the app language', () {
      final ar = NotificationTypeRegistry.kitConfig();
      final en = NotificationTypeRegistry.kitConfig(locale: const Locale('en'));

      final arOrders = ar.channelById(NotificationTypeRegistry.ordersChannelId);
      final enOrders = en.channelById(NotificationTypeRegistry.ordersChannelId);
      final arAlerts = ar.channelById(NotificationTypeRegistry.alertsChannelId);
      final enAlerts = en.channelById(NotificationTypeRegistry.alertsChannelId);

      expect(arOrders?.name, 'الطلبات');
      expect(arOrders?.description, 'ردود الصيدليات وتحديثات حالة طلباتك');
      expect(enOrders?.name, 'Orders');
      expect(
        enOrders?.description,
        'Pharmacy replies and updates to your order status',
      );
      expect(arAlerts?.name, 'تنبيهات النظام');
      expect(enAlerts?.name, 'System alerts');
    });

    test('retention is configurable', () {
      final config = NotificationTypeRegistry.kitConfig(
        retention: const Duration(days: 7),
      );

      expect(config.cacheMaxAge, const Duration(days: 7));
    });

    test('routes known types to the current home route', () {
      for (final type in NotificationTypeRegistry.knownTypes) {
        expect(
          NotificationTypeRegistry.routeFor(type: type, relatedId: 'order-001'),
          '/',
          reason: type,
        );
        expect(
          NotificationTypeRegistry.routeFor(type: type),
          '/',
          reason: type,
        );
      }
    });

    test('unknown types never resolve to a route', () {
      expect(
        NotificationTypeRegistry.routeFor(
          type: 'something_new',
          relatedId: 'order-001',
        ),
        isNull,
      );
      expect(NotificationTypeRegistry.isKnownType('something_new'), isFalse);
    });

    test('unsafe related ids never resolve to a route', () {
      for (final bad in const <String>[
        '../orders',
        'order/001',
        'order?x=1',
        'order#frag',
        'order 001',
        '',
      ]) {
        expect(
          NotificationTypeRegistry.routeFor(
            type: 'pharmacy_reply',
            relatedId: bad,
          ),
          isNull,
          reason: bad,
        );
      }
    });
  });
}
