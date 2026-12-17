import 'dart:ui';

import 'package:flutter_notification_kit/flutter_notification_kit.dart';

import '../../../core/localization/app_localization_config.dart';
import '../../../l10n/generated/app_localizations.dart';

/// The patient app's notification types, channels and provisional routes.
///
/// One file owns the whole mapping so a backend type string cannot drift
/// between the channel it is shown on and the screen its tap opens. Routes
/// are provisional until the backend contract lands: the patient app has no
/// order or chat screens yet, so known types resolve to the current home
/// route, and [routeFor] returns null for anything it cannot validate, so
/// an unknown type can never navigate anywhere.
abstract final class NotificationTypeRegistry {
  static const String ordersChannelId = 'patient_orders';
  static const String alertsChannelId = 'patient_alerts';

  static const Set<String> knownTypes = <String>{
    'pharmacy_reply',
    'patient_order_status_changed',
    'patient_system_alert',
  };

  static const Map<String, String> channelByType = <String, String>{
    'pharmacy_reply': ordersChannelId,
    'patient_order_status_changed': ordersChannelId,
    'patient_system_alert': alertsChannelId,
  };

  /// The channels with their visible text in [locale].
  ///
  /// Android shows these names and descriptions in the system notification
  /// settings, so they follow the app language like the rest of the interface.
  static List<NotificationChannelConfig> channelsFor(AppLocalizations l10n) =>
      <NotificationChannelConfig>[
        NotificationChannelConfig(
          id: ordersChannelId,
          name: l10n.notificationsChannelOrdersName,
          description: l10n.notificationsChannelOrdersDescription,
          importance: NotificationImportance.high,
        ),
        NotificationChannelConfig(
          id: alertsChannelId,
          name: l10n.notificationsChannelAlertsName,
          description: l10n.notificationsChannelAlertsDescription,
          importance: NotificationImportance.high,
        ),
      ];

  /// Builds the kit configuration for this app.
  ///
  /// Scheduling stays disabled (the backend owns timing), retention defaults
  /// to 30 days and stays configurable through [retention]. Channels are
  /// created with the text of [locale], which defaults to Arabic.
  static NotificationKitConfig kitConfig({
    Duration retention = NotificationKitConfig.defaultCacheMaxAge,
    Locale locale = AppLocalizationConfig.fallbackLocale,
  }) => NotificationKitConfig(
    androidIcon: 'ic_launcher',
    channels: channelsFor(lookupAppLocalizations(locale)),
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

    return '/';
  }

  static bool _isSafeSegment(String value) =>
      value.isNotEmpty &&
      !value.contains('/') &&
      !value.contains('?') &&
      !value.contains('#') &&
      !value.contains(' ') &&
      value != '.' &&
      value != '..';
}
