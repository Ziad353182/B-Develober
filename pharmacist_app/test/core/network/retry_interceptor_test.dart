import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/core/network/interceptors/idempotency_interceptor.dart';
import 'package:pharmacist_app/core/network/interceptors/retry_interceptor.dart';

/// Answers a fixed sequence of outcomes, so a test can say "fail twice, then
/// succeed" without a server.
class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this._statusCodes);

  final List<int> _statusCodes;

  /// The options of every attempt, in order. What the idempotency assertions
  /// are made against.
  final List<RequestOptions> attempts = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    attempts.add(options);
    final index = attempts.length - 1;
    final status = index < _statusCodes.length
        ? _statusCodes[index]
        : _statusCodes.last;

    return ResponseBody.fromString('{}', status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const logger = ConsoleAppLogger(isVerbose: false);

  /// A Dio wired exactly as production wires it, minus the auth stack.
  (Dio, _ScriptedAdapter) buildDio(
    List<int> statusCodes, {
    int maxAttempts = 3,
  }) {
    final adapter = _ScriptedAdapter(statusCodes);
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://example.invalid',
        validateStatus: (status) => status != null && status < 400,
      ),
    )..httpClientAdapter = adapter;

    dio.interceptors.addAll(<Interceptor>[
      const IdempotencyInterceptor(),
      RetryInterceptor(
        dio: dio,
        logger: logger,
        maxAttempts: maxAttempts,
        // Near zero, so the test does not wait out a real backoff.
        baseDelay: const Duration(milliseconds: 1),
        maxDelay: const Duration(milliseconds: 2),
      ),
    ]);

    return (dio, adapter);
  }

  test('retries a 503 and succeeds on the second attempt', () async {
    final (dio, adapter) = buildDio(<int>[503, 200]);

    final response = await dio.post<dynamic>('/orders');

    expect(response.statusCode, 200);
    expect(adapter.attempts.length, 2);
  });

  test('retries 408, 429, 502 and 504 as well', () async {
    for (final status in <int>[408, 429, 502, 504]) {
      final (dio, adapter) = buildDio(<int>[status, 200]);

      await dio.post<dynamic>('/orders');

      expect(adapter.attempts.length, 2, reason: '$status');
    }
  });

  test('does NOT retry a 400', () async {
    // A rejected payload produces the same answer every time, and repeating it
    // only makes the user wait for the same error twice.
    final (dio, adapter) = buildDio(<int>[400, 200]);

    await expectLater(
      dio.post<dynamic>('/orders'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.attempts.length, 1);
  });

  test('does not retry 401, 403, 404 or 422', () async {
    for (final status in <int>[401, 403, 404, 422]) {
      final (dio, adapter) = buildDio(<int>[status, 200]);

      await expectLater(
        dio.post<dynamic>('/orders'),
        throwsA(isA<DioException>()),
        reason: '$status',
      );
      expect(adapter.attempts.length, 1, reason: '$status');
    }
  });

  test('gives up at the attempt cap', () async {
    // Three attempts means the first plus two retries, then the error surfaces.
    final (dio, adapter) = buildDio(<int>[503, 503, 503, 503, 503]);

    await expectLater(
      dio.post<dynamic>('/orders'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.attempts.length, 3);
  });

  test('honours a lower cap', () async {
    final (dio, adapter) = buildDio(<int>[503, 503], maxAttempts: 1);

    await expectLater(
      dio.post<dynamic>('/orders'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.attempts.length, 1);
  });

  test('a retry carries the SAME idempotency key', () async {
    // The reason the retry re-enters through `dio.fetch(options)` rather than
    // rebuilding the request: a new key would make the retry a second order.
    final (dio, adapter) = buildDio(<int>[503, 200]);

    await dio.post<dynamic>('/orders');

    final keys = adapter.attempts
        .map((options) => options.headers[IdempotencyInterceptor.headerName])
        .toSet();

    expect(adapter.attempts.length, 2);
    expect(keys.length, 1, reason: 'both attempts must share one key');
    expect(keys.single, isNotNull);
  });
}
