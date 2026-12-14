import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_notification_kit/src/data/notification_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/features/notifications/data/in_memory_notification_local_data_source.dart';
import 'package:pharmacist_app/features/notifications/notifications_module.dart';

final class _FakeAppLogger implements AppLogger {
  final List<String> warnings = <String>[];
  final List<Object?> errors = <Object?>[];

  @override
  void debug(String message, {Object? context}) {}

  @override
  void info(String message, {Object? context}) {}

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) {
    warnings.add(message);
    errors.add(error);
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}

final class _FailingMarkLocal implements NotificationLocalDataSource {
  List<AppNotification> items = <AppNotification>[];

  @override
  Future<List<AppNotification>> readAll() async => List.of(items);

  @override
  Future<void> writeAll(List<AppNotification> notifications) async {
    items = List.of(notifications);
  }

  @override
  Future<void> markAsRead(String id) async {
    throw StateError('cache write failed');
  }

  @override
  Future<void> clear() async => items = <AppNotification>[];
}

final class _SensitiveRemote implements NotificationRemoteDataSource {
  @override
  Future<List<AppNotification>> fetchNotifications() async => <AppNotification>[
    AppNotification(
      id: 'n-sensitive',
      title: 'Secret Title XYZ',
      body: 'Secret Body XYZ',
      type: 'order_confirmed',
      relatedId: 'req-001',
      createdAt: DateTime.utc(2026, 12, 14, 9),
    ),
  ];
}

final class _FailingRemote implements NotificationRemoteDataSource {
  @override
  Future<List<AppNotification>> fetchNotifications() async {
    throw const NotificationFetchException('remote down', statusCode: 503);
  }
}

final class _MemoryLocal implements NotificationLocalDataSource {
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

final class _FakeNotificationService implements LocalNotificationService {
  _FakeNotificationService({this.failInitialize = false});

  final bool failInitialize;
  int initializeCalls = 0;

  @override
  Future<void> initialize() async {
    initializeCalls++;
    if (failInitialize) {
      throw StateError('plugin unavailable');
    }
  }

  @override
  bool get isInitialized => !failInitialize;

  @override
  Future<NotificationPermissionStatus> permissionStatus() async =>
      NotificationPermissionStatus.granted;

  @override
  Future<NotificationPermissionStatus> requestPermission() async =>
      NotificationPermissionStatus.granted;

  @override
  Future<bool> openNotificationSettings() async => true;

  @override
  bool get schedulingEnabled => false;

  @override
  Stream<NotificationLink> get links => const Stream<NotificationLink>.empty();

  @override
  Future<NotificationLink?> initialLink() async => null;

  @override
  Future<void> show(AppNotification notification, {int? badgeNumber}) async {}

  @override
  Future<void> schedule(
    ScheduledAppNotification scheduled, {
    bool requireExactAlarm = true,
  }) async {}

  @override
  Future<void> cancel(int notificationId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<List<int>> pendingNotificationIds() async => const <int>[];

  @override
  Future<bool> canScheduleExactNotifications() async => false;

  @override
  Future<bool> requestExactAlarmsPermission() async => false;

  @override
  Future<void> dispose() async {}
}

NotificationsCubit _cubitFor(
  NotificationRemoteDataSource remote,
  NotificationLocalDataSource local,
  AppLogger logger,
) {
  final repository = NotificationRepositoryImpl(
    remote: remote,
    local: local,
    logger: AppLoggerNotificationLogger(logger),
    retryDelay: (_) async {},
  );
  return NotificationsCubit(
    getNotifications: GetNotifications(repository),
    markAsRead: MarkAsRead(repository),
    logger: AppLoggerNotificationLogger(logger),
  );
}

void main() {
  group('notification logger adapter', () {
    test(
      'a mark as read failure reaches the app logger without content',
      () async {
        final logger = _FakeAppLogger();
        final cubit = _cubitFor(
          _SensitiveRemote(),
          _FailingMarkLocal(),
          logger,
        );
        addTearDown(cubit.close);

        await cubit.load();
        await cubit.markAsRead('n-sensitive');

        expect(cubit.state, isA<NotificationsMarkAsReadFailed>());
        final logged = <String>[
          ...logger.warnings,
          for (final error in logger.errors) '$error',
        ].join('\n');
        expect(logged, contains('Marking notification'));
        expect(logged, isNot(contains('Secret Title XYZ')));
        expect(logged, isNot(contains('Secret Body XYZ')));
      },
    );

    test('a load failure reaches the app logger', () async {
      final logger = _FakeAppLogger();
      final cubit = _cubitFor(_FailingRemote(), _FailingMarkLocal(), logger);
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state, isA<NotificationsError>());
      expect(
        logger.warnings.join('\n'),
        contains('Loading notifications failed.'),
      );
    });
  });

  group('module wiring', () {
    late _FakeAppLogger logger;

    setUp(() async {
      logger = _FakeAppLogger();
      await serviceLocator.reset();
      serviceLocator.registerSingleton<AppLogger>(logger);
    });

    tearDown(() async {
      await serviceLocator.reset();
    });

    test('a cache setup failure falls back to session storage', () async {
      final service = _FakeNotificationService();
      await registerNotificationsModule(
        loadLocalDataSource: (_) async => throw StateError('no directory'),
        createNotificationService: (_) => service,
      );

      expect(
        logger.warnings.join('\n'),
        contains('Notification cache setup failed'),
      );
      final local = serviceLocator<NotificationLocalDataSource>();
      expect(local, isA<InMemoryNotificationLocalDataSource>());

      final result = await serviceLocator<NotificationRepository>()
          .getNotifications();
      expect(result.notifications, isNotEmpty);
      expect(result.isStale, isFalse);
      // The session fallback holds the fetched list without any Hive box.
      expect(await local.readAll(), isNotEmpty);
    });

    test('a plugin init failure is logged once and the inbox loads', () async {
      final service = _FakeNotificationService(failInitialize: true);
      await registerNotificationsModule(
        loadLocalDataSource: (_) async => _MemoryLocal(),
        createNotificationService: (_) => service,
      );

      expect(service.initializeCalls, 1);
      expect(
        logger.warnings.join('\n'),
        contains('Notification service initialization failed'),
      );

      final cubit = serviceLocator<NotificationsCubit>();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state, isA<NotificationsLoaded>());
    });

    test('registration runs once and shares one instance of each', () async {
      var localLoads = 0;
      final service = _FakeNotificationService();
      Future<void> register() => registerNotificationsModule(
        loadLocalDataSource: (_) async {
          localLoads++;
          return _MemoryLocal();
        },
        createNotificationService: (_) => service,
      );

      await register();
      await register();

      expect(localLoads, 1);
      expect(service.initializeCalls, 1);
      expect(
        identical(
          serviceLocator<NotificationRemoteDataSource>(),
          serviceLocator<NotificationRemoteDataSource>(),
        ),
        isTrue,
      );
      expect(
        identical(
          serviceLocator<NotificationLocalDataSource>(),
          serviceLocator<NotificationLocalDataSource>(),
        ),
        isTrue,
      );
      expect(
        identical(
          serviceLocator<NotificationRepository>(),
          serviceLocator<NotificationRepository>(),
        ),
        isTrue,
      );
    });
  });
}
