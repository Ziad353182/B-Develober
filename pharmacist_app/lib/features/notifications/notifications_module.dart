// ignore_for_file: implementation_imports

// The kit barrel exports the interfaces; the concrete plugin adapter, the
// Hive cache and the repository implementation stay behind `src/` imports,
// the same way the kit's own example wires them.

import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_notification_kit/src/core/local_notification_service.dart';
import 'package:flutter_notification_kit/src/data/datasources/notification_local_data_source.dart';
import 'package:flutter_notification_kit/src/data/notification_repository_impl.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/di/service_locator.dart';
import '../../core/logging/app_logger.dart';
import 'data/mock_notification_remote_data_source.dart';
import 'domain/notification_type_registry.dart';

/// Routes kit warnings through the app logger. Messages keep the kit's own
/// wording, which carries ids and statuses only, never notification content.
final class AppLoggerNotificationLogger implements NotificationLogger {
  const AppLoggerNotificationLogger(this._logger);

  final AppLogger _logger;

  @override
  void warning(String message, [Object? error]) {
    _logger.warning(message, error: error);
  }
}

/// Wiring for the notifications feature, following the composition-root
/// pattern in service_locator.dart: the repository is a singleton behind
/// the kit interface, the cubit is a factory because each inbox visit owns
/// a fresh one.
///
/// Backend swap point: this module registers
/// [MockPharmacistNotificationRemoteDataSource]. When the backend contract
/// lands, register `BackendNotificationRemoteDataSource` from the data
/// folder instead; nothing else changes.
///
/// Logout does not delete cached notifications yet. Whether signing out
/// clears the inbox is still an open senior and backend decision, so
/// `NotificationRepository.clear()` is intentionally not called on logout;
/// when the backend lands, notifications are scoped per account there.
Future<void> registerNotificationsModule() async {
  if (serviceLocator.isRegistered<NotificationRepository>()) {
    return;
  }

  final config = NotificationTypeRegistry.kitConfig();
  final directory = await getApplicationDocumentsDirectory();
  Hive.init(directory.path);
  final box = await Hive.openBox<String>('pharmacist_notifications');

  final NotificationLogger logger = serviceLocator.isRegistered<AppLogger>()
      ? AppLoggerNotificationLogger(serviceLocator<AppLogger>())
      : const NoopNotificationLogger();

  final notificationService = FlutterLocalNotificationService(config: config);
  final repository = NotificationRepositoryImpl(
    remote: MockPharmacistNotificationRemoteDataSource(),
    local: HiveNotificationLocalDataSource(box: box, logger: logger),
    logger: logger,
    maxCacheAge: config.cacheMaxAge,
    maxCachedItems: config.cacheMaxItems,
  );

  serviceLocator
    ..registerSingleton<NotificationKitConfig>(config)
    ..registerSingleton<LocalNotificationService>(notificationService)
    ..registerSingleton<NotificationRemoteDataSource>(
      MockPharmacistNotificationRemoteDataSource(),
    )
    ..registerSingleton<NotificationLocalDataSource>(
      HiveNotificationLocalDataSource(box: box, logger: logger),
    )
    ..registerSingleton<NotificationRepository>(repository)
    ..registerSingleton<GetNotifications>(GetNotifications(repository))
    ..registerSingleton<MarkAsRead>(MarkAsRead(repository))
    ..registerFactory<NotificationsCubit>(
      () => NotificationsCubit(
        getNotifications: serviceLocator<GetNotifications>(),
        markAsRead: serviceLocator<MarkAsRead>(),
        logger: logger,
      ),
    );

  try {
    await notificationService.initialize();
  } on Object catch (error, stackTrace) {
    // A notification plugin failure must never block launch: the inbox
    // still works from the cache and the mock remote.
    if (serviceLocator.isRegistered<AppLogger>()) {
      serviceLocator<AppLogger>().warning(
        'Notification service initialization failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
