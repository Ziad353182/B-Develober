import 'package:dio/dio.dart';
import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_notification_kit/src/data/notification_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/config/app_config.dart';
import 'package:pharmacist_app/features/notifications/data/backend_notification_remote_data_source.dart';
import 'package:pharmacist_app/features/notifications/data/mock_notification_remote_data_source.dart';
import 'package:pharmacist_app/features/notifications/domain/notification_type_registry.dart';

/// In-memory stand-in for the kit's Hive cache, same interface, no disk.
final class _MemoryLocalDataSource implements NotificationLocalDataSource {
  List<AppNotification> items = <AppNotification>[];

  @override
  Future<List<AppNotification>> readAll() async => List.of(items);

  @override
  Future<void> writeAll(List<AppNotification> notifications) async {
    items = List.of(notifications);
  }

  @override
  Future<void> markAsRead(String id) async {
    items = <AppNotification>[
      for (final item in items)
        item.id == id ? item.copyWith(isRead: true) : item,
    ];
  }

  @override
  Future<void> clear() async => items = <AppNotification>[];
}

void main() {
  group('MockPharmacistNotificationRemoteDataSource', () {
    test('returns the seeded notifications in a fixed order', () async {
      final remote = MockPharmacistNotificationRemoteDataSource();

      final first = await remote.fetchNotifications();
      final second = await remote.fetchNotifications();

      expect(first.map((item) => item.id), second.map((item) => item.id));
      expect(
        first.map((item) => item.type),
        everyElement(NotificationTypeRegistry.isKnownType),
      );
      expect(first.where((item) => !item.isRead), hasLength(3));
    });

    test('fails every fetch when simulateFailure is on', () async {
      final remote = MockPharmacistNotificationRemoteDataSource(
        simulateFailure: true,
      );

      expect(remote.fetchNotifications(), throwsA(isA<Exception>()));
    });
  });

  group('NotificationRepository with the mock remote', () {
    late _MemoryLocalDataSource local;
    late NotificationRepository repository;

    setUp(() {
      local = _MemoryLocalDataSource();
      repository = NotificationRepositoryImpl(
        remote: MockPharmacistNotificationRemoteDataSource(),
        local: local,
        maxCacheAge: NotificationTypeRegistry.kitConfig().cacheMaxAge,
        retryDelay: (_) async {},
      );
    });

    test('loads notifications and counts the unread ones', () async {
      final result = await repository.getNotifications();

      expect(result.isStale, isFalse);
      expect(result.notifications, hasLength(6));
      expect(await repository.getUnreadCount(), 3);
    });

    test('marking as read updates the local state', () async {
      final result = await repository.getNotifications();
      final unread = result.notifications.firstWhere((item) => !item.isRead);

      await repository.markAsRead(unread.id);

      expect(await repository.getUnreadCount(), 2);
      final cached = await local.readAll();
      expect(cached.firstWhere((item) => item.id == unread.id).isRead, isTrue);
    });

    test('serves the cache stale when the remote fails', () async {
      await repository.getNotifications();
      final failing = NotificationRepositoryImpl(
        remote: MockPharmacistNotificationRemoteDataSource(
          simulateFailure: true,
        ),
        local: local,
        retryDelay: (_) async {},
      );

      final result = await failing.getNotifications();

      expect(result.isStale, isTrue);
      expect(result.notifications, hasLength(6));
    });
  });

  group('BackendNotificationRemoteDataSource', () {
    test('is a stub until the backend contract exists', () async {
      const config = AppConfig(
        environment: 'development',
        apiBaseUrl: '',
        connectTimeout: Duration(seconds: 5),
        receiveTimeout: Duration(seconds: 5),
        enableVerboseLogging: false,
      );
      final stub = BackendNotificationRemoteDataSource(
        dio: Dio(),
        config: config,
      );

      await expectLater(
        stub.fetchNotifications(),
        throwsA(isA<NotificationFetchException>()),
      );
    });
  });
}
