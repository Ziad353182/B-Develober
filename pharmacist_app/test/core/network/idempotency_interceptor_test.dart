import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/network/idempotency_key.dart';
import 'package:pharmacist_app/core/network/interceptors/idempotency_interceptor.dart';

void main() {
  const interceptor = IdempotencyInterceptor();

  /// Runs the interceptor's `onRequest` and returns the options it mutated.
  RequestOptions run(RequestOptions options) {
    interceptor.onRequest(options, RequestInterceptorHandler());
    return options;
  }

  group('IdempotencyKey', () {
    test('generates a version 4 UUID in canonical form', () {
      final key = IdempotencyKey.generate();

      expect(
        key,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
            r'[0-9a-f]{12}$',
          ),
        ),
      );
    });

    test('does not repeat', () {
      final keys = List<String>.generate(100, (_) => IdempotencyKey.generate());

      expect(keys.toSet().length, 100);
    });
  });

  group('IdempotencyInterceptor', () {
    test('adds a key to POST', () {
      final options = run(RequestOptions(path: '/orders', method: 'POST'));

      expect(options.headers[IdempotencyInterceptor.headerName], isNotNull);
    });

    test('adds a key to PUT, PATCH and DELETE', () {
      for (final method in <String>['PUT', 'PATCH', 'DELETE']) {
        final options = run(RequestOptions(path: '/orders', method: method));

        expect(
          options.headers[IdempotencyInterceptor.headerName],
          isNotNull,
          reason: method,
        );
      }
    });

    test('does NOT add a key to GET', () {
      // A read changes nothing, and a key on it invites the backend to cache a
      // read under a key the client invented.
      final options = run(RequestOptions(path: '/orders', method: 'GET'));

      expect(options.headers[IdempotencyInterceptor.headerName], isNull);
      expect(options.extra[IdempotencyInterceptor.extraKey], isNull);
    });

    test('is case insensitive about the method', () {
      final options = run(RequestOptions(path: '/orders', method: 'post'));

      expect(options.headers[IdempotencyInterceptor.headerName], isNotNull);
    });

    test('stores the key on extra so a retry can find it', () {
      final options = run(RequestOptions(path: '/orders', method: 'POST'));

      expect(
        options.extra[IdempotencyInterceptor.extraKey],
        options.headers[IdempotencyInterceptor.headerName],
      );
    });

    test('a retry of the same options reuses the SAME key', () {
      // The whole point of the interceptor. A retry re-enters through
      // `dio.fetch(options)` with these exact options; if the key changed, the
      // backend would treat the second attempt as a second order.
      final options = RequestOptions(path: '/orders', method: 'POST');

      run(options);
      final firstKey = options.headers[IdempotencyInterceptor.headerName];

      // Second pass: exactly what `dio.fetch(options)` causes.
      run(options);
      final secondKey = options.headers[IdempotencyInterceptor.headerName];

      expect(secondKey, firstKey);
    });

    test('two separate requests get different keys', () {
      final first = run(RequestOptions(path: '/orders', method: 'POST'));
      final second = run(RequestOptions(path: '/orders', method: 'POST'));

      expect(
        first.headers[IdempotencyInterceptor.headerName],
        isNot(second.headers[IdempotencyInterceptor.headerName]),
      );
    });

    test('honours a key the caller pinned', () {
      final options = RequestOptions(
        path: '/orders',
        method: 'POST',
        extra: <String, dynamic>{IdempotencyInterceptor.extraKey: 'pinned-key'},
      );

      run(options);

      expect(options.headers[IdempotencyInterceptor.headerName], 'pinned-key');
    });
  });
}
