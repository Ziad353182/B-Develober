import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/app_exception.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/error/failure_mapper.dart';
import 'package:pharmacist_app/core/error/failure_message_resolver.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

import '../../support/test_harness.dart';

void main() {
  const mapper = FailureMapper();
  const resolver = FailureMessageResolver();

  late AppLocalizations english;
  late AppLocalizations arabic;

  setUpAll(() async {
    english = await loadLocalizations(AppLocalizationConfig.english);
    arabic = await loadLocalizations(AppLocalizationConfig.arabic);
  });

  group('FailureMapper', () {
    test('maps each exception to its failure', () {
      expect(mapper.map(const NetworkException('x')), isA<NetworkFailure>());
      expect(mapper.map(const TimeoutException('x')), isA<TimeoutFailure>());
      expect(
        mapper.map(const UnauthorizedException('x')),
        isA<UnauthorizedFailure>(),
      );
      expect(
        mapper.map(const ForbiddenException('x')),
        isA<ForbiddenFailure>(),
      );
      expect(mapper.map(const CacheException('x')), isA<CacheFailure>());
      expect(
        mapper.map(const CancelledException('x')),
        isA<CancelledFailure>(),
      );
    });

    test('carries the error code and the server message across', () {
      // The gap this closes: a mapper that drops these leaves the screen with
      // nothing to branch on and nothing specific to show.
      const exception = ServerException(
        'debug text',
        statusCode: 409,
        errorCode: 'ORDER_ALREADY_DISPATCHED',
        serverMessage: 'This order has already been dispatched.',
      );

      final failure = mapper.map(exception) as ServerFailure;

      expect(failure.statusCode, 409);
      expect(failure.errorCode, 'ORDER_ALREADY_DISPATCHED');
      expect(failure.serverMessage, 'This order has already been dispatched.');
    });

    test('carries validation field errors and the code', () {
      const exception = ValidationException(
        'invalid',
        fieldErrors: <String, List<String>>{
          'licence': <String>['required'],
        },
        errorCode: 'VALIDATION_FAILED',
      );

      final failure = mapper.map(exception) as ValidationFailure;

      expect(failure.fieldErrors['licence'], <String>['required']);
      expect(failure.errorCode, 'VALIDATION_FAILED');
    });

    test('maps an unknown error to unexpected', () {
      expect(mapper.map(StateError('boom')), isA<UnexpectedFailure>());
    });
  });

  group('FailureDetails', () {
    test('reads the code off whichever case carries one', () {
      expect(const Failure.server(errorCode: 'A').errorCode, 'A');
      expect(const Failure.unauthorized(errorCode: 'B').errorCode, 'B');
      expect(const Failure.network().errorCode, isNull);
    });

    test('normalises a blank server message to null', () {
      // So a caller checks for absence one way rather than two.
      expect(const Failure.server(serverMessage: '   ').serverMessage, isNull);
      expect(const Failure.server(serverMessage: '').serverMessage, isNull);
    });

    test('isRetryable is true only where a second attempt can help', () {
      expect(const Failure.network().isRetryable, isTrue);
      expect(const Failure.timeout().isRetryable, isTrue);
      expect(const Failure.server(statusCode: 503).isRetryable, isTrue);

      expect(const Failure.server(statusCode: 404).isRetryable, isFalse);
      expect(const Failure.validation().isRetryable, isFalse);
      expect(const Failure.unauthorized().isRetryable, isFalse);
      expect(const Failure.forbidden().isRetryable, isFalse);
      expect(const Failure.cancelled().isRetryable, isFalse);
    });

    test('a cancellation is identifiable', () {
      expect(const Failure.cancelled().isCancellation, isTrue);
      expect(const Failure.network().isCancellation, isFalse);
    });
  });

  group('FailureMessageResolver', () {
    test('prefers the backend message over the bundled string', () {
      // The behaviour the whole class exists for: the backend knows why *this*
      // order was refused and the bundled string does not.
      const failure = Failure.server(
        serverMessage: 'The warehouse has no stock of this item.',
      );

      expect(
        resolver.resolve(failure, english),
        'The warehouse has no stock of this item.',
      );
      expect(resolver.resolve(failure, english), isNot(english.errorServer));
    });

    test(
      'falls back to the bundled string when there is no server message',
      () {
        expect(
          resolver.resolve(const Failure.server(), english),
          english.errorServer,
        );
        expect(
          resolver.resolve(const Failure.network(), english),
          english.errorNetwork,
        );
      },
    );

    test('falls back in the active language', () {
      expect(
        resolver.resolve(const Failure.network(), arabic),
        arabic.errorNetwork,
      );
    });

    test('a blank server message falls back rather than showing nothing', () {
      expect(
        resolver.resolve(const Failure.server(serverMessage: '  '), english),
        english.errorServer,
      );
    });

    test('fallback ignores the server message by design', () {
      const failure = Failure.server(serverMessage: 'specific');

      expect(resolver.fallback(failure, english), english.errorServer);
    });

    test('a cache failure reads as a storage problem, not a generic one', () {
      expect(
        resolver.resolve(const Failure.cache(), english),
        english.errorStorage,
      );
    });
  });
}
