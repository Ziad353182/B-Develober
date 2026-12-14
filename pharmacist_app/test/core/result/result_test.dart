import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/result/result.dart';

void main() {
  group('Result', () {
    test('reports which branch it is', () {
      const Result<int> success = Success<int>(1);
      const Result<int> failure = FailureResult<int>(Failure.network());

      expect(success.isSuccess, isTrue);
      expect(success.isFailure, isFalse);
      expect(failure.isFailure, isTrue);
    });

    test('folds a success onto its value', () {
      const Result<int> result = Success<int>(7);

      expect(result.fold(onSuccess: (value) => value, onFailure: (_) => -1), 7);
    });

    test('folds a failure onto the other branch', () {
      const Result<int> result = FailureResult<int>(Failure.timeout());

      expect(
        result.fold(onSuccess: (value) => value, onFailure: (_) => -1),
        -1,
      );
    });

    test('valueOrNull and failureOrNull read only their own branch', () {
      expect(const Success<int>(3).valueOrNull, 3);
      expect(const Success<int>(3).failureOrNull, isNull);
      expect(
        const FailureResult<int>(Failure.cache()).failureOrNull,
        isA<CacheFailure>(),
      );
      expect(const FailureResult<int>(Failure.cache()).valueOrNull, isNull);
    });

    test('map transforms a success', () {
      const Result<int> result = Success<int>(4);

      expect(result.map((value) => value * 2).valueOrNull, 8);
    });

    test('map keeps a failure untouched', () {
      const Result<int> result = FailureResult<int>(Failure.network());

      expect(
        result.map((value) => value * 2).failureOrNull,
        isA<NetworkFailure>(),
      );
    });
  });
}
