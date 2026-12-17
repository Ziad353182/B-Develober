import 'dart:ui';

import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/features/notifications/domain/notification_type_registry.dart';

void main() {
  group('NotificationTypeRegistry', () {
    test('knows exactly the ten pharmacist types', () {
      const expected = <String>{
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

      expect(NotificationTypeRegistry.knownTypes, expected);
    });

    test('does not leak patient types into the pharmacist app', () {
      for (final type in const <String>[
        'pharmacy_reply',
        'patient_order_status_changed',
        'patient_system_alert',
      ]) {
        expect(NotificationTypeRegistry.isKnownType(type), isFalse);
        expect(
          NotificationTypeRegistry.routeFor(type: type, relatedId: 'req-001'),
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
      final arOffers = ar.channelById(NotificationTypeRegistry.offersChannelId);
      final enOffers = en.channelById(NotificationTypeRegistry.offersChannelId);
      final arAlerts = ar.channelById(NotificationTypeRegistry.alertsChannelId);
      final enAlerts = en.channelById(NotificationTypeRegistry.alertsChannelId);

      expect(arOrders?.name, 'الطلبات');
      expect(arOrders?.description, 'تحديثات طلبات الروشتات والردود');
      expect(enOrders?.name, 'Orders');
      expect(enOrders?.description, 'Prescription request updates and replies');
      expect(arOffers?.name, 'العروض والأسعار');
      expect(enOffers?.name, 'Offers & prices');
      expect(arAlerts?.name, 'تنبيهات الحساب');
      expect(enAlerts?.name, 'Account alerts');
    });

    test('retention is configurable', () {
      final config = NotificationTypeRegistry.kitConfig(
        retention: const Duration(days: 7),
      );

      expect(config.cacheMaxAge, const Duration(days: 7));
    });

    test('routes order types to the request when an id is present', () {
      expect(
        NotificationTypeRegistry.routeFor(
          type: 'order_confirmed',
          relatedId: 'req-001',
        ),
        '/requests/req-001',
      );
      expect(
        NotificationTypeRegistry.routeFor(
          type: 'order_status_changed',
          relatedId: 'req-002',
        ),
        '/requests/req-002',
      );
    });

    test('falls back to the list route without a related id', () {
      expect(
        NotificationTypeRegistry.routeFor(type: 'order_confirmed'),
        '/requests',
      );
      expect(
        NotificationTypeRegistry.routeFor(type: 'dispute_reply'),
        '/requests',
      );
    });

    test('routes dispute replies to the chosen order', () {
      expect(
        NotificationTypeRegistry.routeFor(
          type: 'dispute_reply',
          relatedId: 'req-003',
        ),
        '/requests/req-003/chosen-order',
      );
    });

    test('routes account, cart and home types to existing routes', () {
      expect(
        NotificationTypeRegistry.routeFor(type: 'account_status'),
        '/account',
      );
      expect(
        NotificationTypeRegistry.routeFor(type: 'cart_price_changed'),
        '/cart',
      );
      expect(
        NotificationTypeRegistry.routeFor(
          type: 'product_back_in_stock',
          relatedId: 'prod-1',
        ),
        '/cart',
      );
      expect(NotificationTypeRegistry.routeFor(type: 'promotion'), '/home');
      expect(NotificationTypeRegistry.routeFor(type: 'system_alert'), '/home');
    });

    test('unknown types never resolve to a route', () {
      expect(
        NotificationTypeRegistry.routeFor(
          type: 'something_new',
          relatedId: 'req-001',
        ),
        isNull,
      );
      expect(NotificationTypeRegistry.isKnownType('something_new'), isFalse);
    });

    test('unsafe related ids never resolve to a route', () {
      for (final bad in const <String>[
        '../account',
        'req-001/extra',
        'req?x=1',
        'req#frag',
        'req 001',
        '',
      ]) {
        expect(
          NotificationTypeRegistry.routeFor(
            type: 'order_confirmed',
            relatedId: bad,
          ),
          isNull,
          reason: bad,
        );
      }
    });
  });
}
