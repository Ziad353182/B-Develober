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
import '../../core/localization/app_localization_config.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/logging/app_logger.dart';
import 'data/in_memory_notification_local_data_source.dart';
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
Future<void> registerNotificationsModule({
  Future<NotificationLocalDataSource> Function(NotificationLogger logger)?
  loadLocalDataSource,
  LocalNotificationService Function(NotificationKitConfig config)?
  createNotificationService,
}) async {
  if (serviceLocator.isRegistered<NotificationRepository>()) {
    return;
  }

  // The composition root restores the language before feature modules run,
  // so the channels are created in the language the app opens in.
  final locale = serviceLocator.isRegistered<LocaleController>()
      ? serviceLocator<LocaleController>().state
      : AppLocalizationConfig.fallbackLocale;
  final config = NotificationTypeRegistry.kitConfig(locale: locale);
  final NotificationLogger logger = serviceLocator.isRegistered<AppLogger>()
      ? AppLoggerNotificationLogger(serviceLocator<AppLogger>())
      : const NoopNotificationLogger();

  final local = await _loadLocalSafely(loadLocalDataSource, logger);

  final remote = MockPharmacistNotificationRemoteDataSource();
  final notificationService =
      createNotificationService?.call(config) ??
      FlutterLocalNotificationService(config: config);
  final repository = NotificationRepositoryImpl(
    remote: remote,
    local: local,
    logger: logger,
    maxCacheAge: config.cacheMaxAge,
    maxCachedItems: config.cacheMaxItems,
  );

  serviceLocator
    ..registerSingleton<NotificationKitConfig>(config)
    ..registerSingleton<LocalNotificationService>(notificationService)
    ..registerSingleton<NotificationRemoteDataSource>(remote)
    ..registerSingleton<NotificationLocalDataSource>(local)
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

/// A cache setup failure must never block launch: the inbox still loads
/// from the remote, with session-only storage for this launch and no retry.
Future<NotificationLocalDataSource> _loadLocalSafely(
  Future<NotificationLocalDataSource> Function(NotificationLogger logger)?
  loadLocalDataSource,
  NotificationLogger logger,
) async {
  try {
    return await (loadLocalDataSource?.call(logger) ??
        _hiveLocalDataSource(logger));
  } on Object catch (error) {
    logger.warning(
      'Notification cache setup failed. Using session-only storage '
      'for this launch.',
      error,
    );
    return InMemoryNotificationLocalDataSource();
  }
}

Future<NotificationLocalDataSource> _hiveLocalDataSource(
  NotificationLogger logger,
) async {
  final directory = await getApplicationDocumentsDirectory();
  Hive.init(directory.path);
  final box = await Hive.openBox<String>('pharmacist_notifications');
  return HiveNotificationLocalDataSource(box: box, logger: logger);
}
