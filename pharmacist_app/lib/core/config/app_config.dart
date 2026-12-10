import 'app_environment.dart';

/// Immutable, build-time configuration of the application.
///
/// Values come from `--dart-define-from-file`, never from source control, so
/// that no environment specific endpoint is hard coded into the binary.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.connectTimeout,
    required this.receiveTimeout,
    required this.enableVerboseLogging,
  });

  /// Reads the configuration injected by the build command.
  factory AppConfig.fromEnvironment() {
    const environmentKey = String.fromEnvironment(
      'ENVIRONMENT',
      defaultValue: 'development',
    );
    const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    const connectTimeoutMs = int.fromEnvironment(
      'CONNECT_TIMEOUT_MS',
      defaultValue: 30000,
    );
    const receiveTimeoutMs = int.fromEnvironment(
      'RECEIVE_TIMEOUT_MS',
      defaultValue: 30000,
    );
    const enableVerboseLogging = bool.fromEnvironment(
      'ENABLE_VERBOSE_LOGGING',
      defaultValue: true,
    );

    return const AppConfig(
      environment: environmentKey,
      apiBaseUrl: apiBaseUrl,
      connectTimeout: Duration(milliseconds: connectTimeoutMs),
      receiveTimeout: Duration(milliseconds: receiveTimeoutMs),
      enableVerboseLogging: enableVerboseLogging,
    );
  }

  final String environment;

  /// Root URL of the backend REST API. Always HTTPS outside development.
  final String apiBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableVerboseLogging;

  AppEnvironment get appEnvironment => AppEnvironment.fromKey(environment);

  bool get isProduction => appEnvironment.isProduction;
}
