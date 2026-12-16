import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/error/failure_mapper.dart';
import '../../core/error/failure_message_resolver.dart';
import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/network/auth_token_provider.dart';
import '../../core/network/dio_factory.dart';
import '../../core/network/network_exception_mapper.dart';
import '../../core/notifications/push_notification_service.dart';
import '../../core/storage/key_value_storage_service.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../features/notifications/notifications_module.dart';

/// The single service locator instance of the application.
final GetIt serviceLocator = GetIt.instance;

/// Composition root: the one place that knows which implementation
/// satisfies each interface.
///
/// Registrations are written by hand rather than generated, which keeps the
/// wiring readable and avoids a code generation step for something that
/// changes once per feature.
Future<void> configureDependencies() async {
  final config = AppConfig.fromEnvironment();
  final logger = ConsoleAppLogger(isVerbose: config.enableVerboseLogging);

  // Preferences resolve eagerly: the plugin needs an asynchronous handshake
  // with the platform before its first synchronous read.
  final preferences = await SharedPreferences.getInstance();

  // Placeholder credentials source until the authentication feature
  // supplies the real one.
  const tokenProvider = UnauthenticatedTokenProvider();
  final dio = DioFactory(config, logger, tokenProvider).create();
  final pushNotifications = NoopPushNotificationService(logger);

  serviceLocator
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<AppLogger>(logger)
    ..registerSingleton<KeyValueStorageService>(
      SharedPreferencesStorageService(preferences),
    )
    ..registerSingleton<SecureStorageService>(
      FlutterSecureStorageService.withDefaults(),
    )
    ..registerSingleton<AuthTokenProvider>(tokenProvider)
    ..registerSingleton<NetworkExceptionMapper>(const NetworkExceptionMapper())
    ..registerSingleton<Dio>(dio)
    ..registerSingleton<ApiClient>(ApiClient(dio))
    ..registerSingleton<FailureMapper>(const FailureMapper())
    ..registerSingleton<FailureMessageResolver>(const FailureMessageResolver())
    ..registerSingleton<PushNotificationService>(pushNotifications);

  await registerNotificationsModule();
  await pushNotifications.initialize();
}

/// Releases every registration. Used by widget tests between cases.
Future<void> resetDependencies() => serviceLocator.reset();
