import 'package:flutter_notification_kit/flutter_notification_kit.dart';

/// Session-only local store used when the Hive cache cannot be set up.
///
/// Nothing here survives the launch: the inbox still loads from the remote,
/// but no cache persistence is claimed for the session.
final class InMemoryNotificationLocalDataSource
    implements NotificationLocalDataSource {
  List<AppNotification> _items = <AppNotification>[];

  @override
  Future<List<AppNotification>> readAll() async {
    final items = List<AppNotification>.of(_items)
      ..sort(
        (AppNotification a, AppNotification b) =>
            b.createdAt.compareTo(a.createdAt),
      );
    return items;
  }

  @override
  Future<void> writeAll(List<AppNotification> notifications) async {
    _items = List<AppNotification>.of(notifications);
  }

  @override
  Future<void> markAsRead(String id) async {
    _items = <AppNotification>[
      for (final item in _items)
        item.id == id ? item.copyWith(isRead: true) : item,
    ];
  }

  @override
  Future<void> clear() async => _items = <AppNotification>[];
}
