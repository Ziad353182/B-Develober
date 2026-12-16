import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_info/app_info.dart';
import '../../core/config/app_config.dart';
import '../../core/error/crash_reporter.dart';
import '../../core/error/failure_mapper.dart';
import '../../core/error/failure_message_resolver.dart';
import '../../core/lifecycle/app_lifecycle_observer.dart';
import '../../core/localization/app_formatters.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/network/auth_token_provider.dart';
import '../../core/network/dio_factory.dart';
import '../../core/network/network_exception_mapper.dart';
import '../../core/network/network_status.dart';
import '../../core/network/token_refresh_coordinator.dart';
import '../../core/notifications/push_notification_service.dart';
import '../../core/permissions/permission_service.dart';
import '../../core/storage/key_value_storage_service.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../features/auth/auth_module.dart';
import '../../features/auth/data/repositories/session_token_provider.dart';
import '../../features/notifications/notifications_module.dart';
import '../../features/patient_request/patient_request_module.dart';
import '../../features/registration/registration_module.dart';
import '../../features/warehouse/warehouse_module.dart';

/// The single service locator instance of the application.
final GetIt serviceLocator = GetIt.instance;

/// Composition root: the one place that knows which implementation satisfies
/// each interface.
///
/// Registrations are written **by hand**. No `injectable`, no annotations, no
/// generated wiring. The whole graph is forty lines that can be read top to
/// bottom, the order of construction is visible, and nothing has to be
/// regenerated to add a dependency. Keep it that way: a generator earns its
/// place when the graph is too large to read, and this one is not.
///
/// Features register their own dependencies through [registerFeatureModules],
/// so this file does not grow a section per feature.
Future<void> configureDependencies() async {
  await _registerCore();
  await registerFeatureModules();
}

/// Everything the application needs before any feature exists.
///
/// The order matters and is deliberate: configuration and logging first,
/// because everything else reports through them; then the asynchronous platform
/// handshakes; then the HTTP stack, which depends on all of the above.
Future<void> _registerCore() async {
  final config = AppConfig.fromEnvironment();
  final logger = ConsoleAppLogger(isVerbose: config.enableVerboseLogging);
  final crashReporter = LoggingCrashReporter(logger);

  // Both need an asynchronous handshake with the platform before their first
  // synchronous read, so they are resolved here rather than lazily.
  final preferences = await SharedPreferences.getInstance();
  final appInfo = await _loadAppInfo(logger);

  final storage = SharedPreferencesStorageService(preferences);

  // `intl` needs its locale data before the first `DateFormat`; see
  // `AppFormatters.ensureLocaleData`.
  await AppFormatters.ensureLocaleData();

  // The language is restored before the HTTP stack is built, because the
  // `Accept-Language` header reads from this controller.
  final localeController = LocaleController(storage, logger)..restore();

  // The HTTP stack and the authentication feature need each other: Dio needs
  // something to read the access token from, and the thing that reads it
  // needs an `ApiClient` to call `/api/auth/refresh` with. These two adapters
  // break the cycle by resolving the real provider at call time instead of at
  // construction time — by which point `registerAuthModule` has run.
  //
  // The composition root is the right place for this. It is the one file
  // allowed to know both sides; putting the lookup in `core/network` would
  // make the HTTP layer depend on the auth feature, and putting it in the
  // feature would not help, because Dio is built first either way.
  const tokenProvider = _LateAuthTokenProvider();
  final refreshCoordinator = TokenRefreshCoordinator(
    const _LateTokenRefresher(),
    logger,
  );

  final dio = DioFactory(
    config: config,
    logger: logger,
    tokenProvider: tokenProvider,
    refreshCoordinator: refreshCoordinator,
    appInfo: appInfo,
    languageTag: () => localeController.languageTag,
  ).create();

  final pushNotifications = NoopPushNotificationService(logger);
  final networkStatus = ConnectivityNetworkStatus();
  final lifecycleObserver = AppLifecycleObserver(logger)..attach();

  serviceLocator
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<AppLogger>(logger)
    ..registerSingleton<CrashReporter>(crashReporter)
    ..registerSingleton<AppInfo>(appInfo)
    ..registerSingleton<KeyValueStorageService>(storage)
    ..registerSingleton<SecureStorageService>(
      FlutterSecureStorageService.withDefaults(),
    )
    ..registerSingleton<LocaleController>(localeController)
    ..registerSingleton<AuthTokenProvider>(tokenProvider)
    ..registerSingleton<TokenRefreshCoordinator>(refreshCoordinator)
    ..registerSingleton<NetworkExceptionMapper>(const NetworkExceptionMapper())
    ..registerSingleton<Dio>(dio)
    ..registerSingleton<ApiClient>(ApiClient(dio))
    ..registerSingleton<NetworkStatus>(networkStatus)
    ..registerSingleton<PermissionService>(const DevicePermissionService())
    ..registerSingleton<FailureMapper>(const FailureMapper())
    ..registerSingleton<FailureMessageResolver>(const FailureMessageResolver())
    ..registerSingleton<AppLifecycleObserver>(lifecycleObserver)
    ..registerSingleton<PushNotificationService>(pushNotifications);

  await pushNotifications.initialize();
}

/// The seam features register through.
///
/// Each feature exposes one `registerXModule()` function next to its code and
/// adds a call here. The point is that a feature's wiring lives with the
/// feature, and this file stays a list of what the app is made of rather than a
/// transcript of every screen's dependencies.
///
/// A feature module registers its data sources, repositories and use cases as
/// singletons and its cubits as factories — a cubit holds the state of one
/// screen, and a singleton cubit is the same screen's state leaking into the
/// next visit to it.
///
/// ```dart
/// Future<void> registerFeatureModules() async {
///   registerAuthenticationModule();
///   registerOrdersModule();
/// }
/// ```
Future<void> registerFeatureModules() async {
  registerPatientRequestModule();
  registerWarehouseModule();
  await registerNotificationsModule();
  registerAuthModule();
  registerRegistrationModule();
}

/// Reads the bundle identity, tolerating a platform that cannot supply it.
///
/// A failure here must not stop the app: the version is used for a header and
/// for the update gate, and neither is worth refusing to launch over.
Future<AppInfo> _loadAppInfo(AppLogger logger) async {
  try {
    return await AppInfo.load();
  } on Object catch (error, stackTrace) {
    logger.warning(
      'Could not read the package info; falling back to an unknown version',
      error: error,
      stackTrace: stackTrace,
    );
    return AppInfo.unknown();
  }
}

/// Releases every registration. Used by widget tests between cases.
Future<void> resetDependencies() async {
  if (serviceLocator.isRegistered<AppLifecycleObserver>()) {
    serviceLocator<AppLifecycleObserver>().detach();
  }
  if (serviceLocator.isRegistered<NetworkStatus>()) {
    await serviceLocator<NetworkStatus>().dispose();
  }
  await serviceLocator.reset();
}

/// Reads the access token from the authentication feature, once it exists.
///
/// Reports a signed-out session until `registerAuthModule` has run, which is
/// both true and the safe answer: a request made before the feature is wired
/// goes out unauthenticated rather than crashing on a missing registration.
class _LateAuthTokenProvider implements AuthTokenProvider {
  const _LateAuthTokenProvider();

  SessionTokenProvider? get _delegate =>
      serviceLocator.isRegistered<SessionTokenProvider>()
      ? serviceLocator<SessionTokenProvider>()
      : null;

  @override
  Future<String?> readAccessToken() async => await _delegate?.readAccessToken();

  @override
  Future<void> onSessionExpired() async => _delegate?.onSessionExpired();
}

/// Renews the session through the authentication feature, once it exists.
class _LateTokenRefresher implements TokenRefresher {
  const _LateTokenRefresher();

  @override
  Future<TokenRefreshOutcome> refresh() async {
    if (!serviceLocator.isRegistered<SessionTokenProvider>()) {
      return TokenRefreshOutcome.sessionExpired;
    }
    return serviceLocator<SessionTokenProvider>().refresh();
  }
}
