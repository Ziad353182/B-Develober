import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/config/app_config.dart';
import 'package:pharmacist_app/core/config/app_environment.dart';
import 'package:pharmacist_app/core/error/app_exception.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/error/failure_mapper.dart';
import 'package:pharmacist_app/core/result/result.dart';

void main() {
  group('AppEnvironment', () {
    test('resolves a known key', () {
      expect(AppEnvironment.fromKey('production'), AppEnvironment.production);
    });

    test('falls back to development for an unknown key', () {
      expect(AppEnvironment.fromKey('qa'), AppEnvironment.development);
    });
  });

  group('AppConfig', () {
    test('defaults to development when nothing is injected', () {
      final config = AppConfig.fromEnvironment();

      expect(config.appEnvironment, AppEnvironment.development);
      expect(config.isProduction, isFalse);
    });
  });

  group('FailureMapper', () {
    const mapper = FailureMapper();

    test('maps an unauthorized exception to an unauthorized failure', () {
      const exception = UnauthorizedException('expired');

      expect(mapper.map(exception), isA<UnauthorizedFailure>());
    });

    test('carries validation field errors across', () {
      const exception = ValidationException(
        'invalid',
        fieldErrors: <String, List<String>>{
          'licence': <String>['required'],
        },
      );

      final failure = mapper.map(exception) as ValidationFailure;

      expect(failure.fieldErrors['licence'], <String>['required']);
    });

    test('maps an unknown error to an unexpected failure', () {
      expect(mapper.map(StateError('boom')), isA<UnexpectedFailure>());
    });
  });

  group('Result', () {
    test('folds a success onto its value', () {
      const Result<int> result = Success<int>(7);

      expect(result.fold(onSuccess: (value) => value, onFailure: (_) => -1), 7);
    });

    test('keeps the failure when mapping', () {
      const Result<int> result = FailureResult<int>(Failure.network());

      expect(
        result.map((value) => value * 2).failureOrNull,
        isA<NetworkFailure>(),
      );
    });
  });
}
