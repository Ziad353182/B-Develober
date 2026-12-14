import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_notification_kit/src/data/notification_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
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
}
