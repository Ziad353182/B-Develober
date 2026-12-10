/// The deployment environments the application can be built for.
///
/// The active value is injected at build time through
/// `--dart-define-from-file=config/<environment>.json`.
enum AppEnvironment {
  development('development'),
  staging('staging'),
  production('production');

  const AppEnvironment(this.key);

  /// Value expected in the `ENVIRONMENT` compile-time variable.
  final String key;

  /// Resolves [key] to an [AppEnvironment], falling back to [development]
  /// when the build was started without an environment file.
  static AppEnvironment fromKey(String key) {
    for (final environment in AppEnvironment.values) {
      if (environment.key == key) {
        return environment;
      }
    }
    return AppEnvironment.development;
  }

  bool get isProduction => this == AppEnvironment.production;
}
