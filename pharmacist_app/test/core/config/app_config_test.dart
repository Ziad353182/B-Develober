import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/config/app_config.dart';
import 'package:pharmacist_app/core/config/app_environment.dart';

void main() {
  group('AppEnvironment', () {
    test('resolves a known key', () {
      expect(AppEnvironment.fromKey('production'), AppEnvironment.production);
      expect(AppEnvironment.fromKey('staging'), AppEnvironment.staging);
    });

    test('falls back to development for an unknown key', () {
      // A build started without an environment file must not be taken for
      // production.
      expect(AppEnvironment.fromKey('qa'), AppEnvironment.development);
      expect(AppEnvironment.fromKey(''), AppEnvironment.development);
    });
  });

  group('AppConfig', () {
    test('defaults to development when nothing is injected', () {
      final config = AppConfig.fromEnvironment();

      expect(config.appEnvironment, AppEnvironment.development);
      expect(config.isProduction, isFalse);
    });

    test('has usable timeouts even with no dart-defines', () {
      final config = AppConfig.fromEnvironment();

      expect(config.connectTimeout, greaterThan(Duration.zero));
      expect(config.receiveTimeout, greaterThan(Duration.zero));
    });
  });
}
