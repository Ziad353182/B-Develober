import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';

import '../../logging/app_logger.dart';

/// Retries a request that failed for a reason a second attempt can fix.
///
/// Only those reasons: a timeout, a dropped connection, and the status codes
/// that mean "not now" rather than "not ever" — 408, 429, 502, 503 and 504.
/// A 400 or a 422 is the payload being wrong, and sending it again produces the
/// same answer while making the user wait for it twice. A 401 belongs to
/// [AuthInterceptor], which refreshes rather than repeats.
///
/// Backoff is exponential **with jitter**. Without jitter, every client that
/// hit the same 503 retries at the same instant, and the backend that was
/// briefly overloaded is overloaded again by the retries — the thundering herd
/// the retry was supposed to ride out. The jitter is full: a random point in
/// the window rather than the end of it.
///
/// The retry re-enters through `dio.fetch` with the **original**
/// [RequestOptions], so the `Idempotency-Key` that
/// [IdempotencyInterceptor] stored on `options.extra` is the same on every
/// attempt. Rebuilding the options would mint a new key and the backend would
/// treat the retry as a second order.
class RetryInterceptor extends Interceptor {
  const RetryInterceptor({
    required this._dio,
    required this._logger,
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 400),
    this.maxDelay = const Duration(seconds: 8),
  });

  final Dio _dio;
  final AppLogger _logger;

  /// Total attempts, the first included. Three means at most two retries:
  /// enough to ride out a blip, few enough that a real outage surfaces quickly
  /// instead of leaving the pharmacist watching a spinner.
  final int maxAttempts;

  final Duration baseDelay;

  /// Ceiling on a single wait, so the exponent cannot grow without bound.
  final Duration maxDelay;

  /// Counts attempts on `options.extra`, which survives the re-entry.
  static const String attemptKey = 'retry_attempt';

  /// Status codes worth repeating.
  static const Set<int> retryableStatusCodes = <int>{408, 429, 502, 503, 504};

  static final Random _random = Random();

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    // `attempt` counts the retries already made, so the attempts made so far
    // is one more than that.
    final attempt = _attemptOf(options);
    final attemptsMade = attempt + 1;

    if (!_isRetryable(err) || attemptsMade >= maxAttempts) {
      handler.next(err);
      return;
    }

    final delay = _delayFor(attempt);
    _logger.debug(
      'Retrying ${options.method} ${options.uri.path} '
      '(attempt ${attemptsMade + 1} of $maxAttempts) in '
      '${delay.inMilliseconds}ms',
    );

    await Future<void>.delayed(delay);

    options.extra[attemptKey] = attempt + 1;

    try {
      // `fetch` re-runs the whole chain with these exact options, which is what
      // preserves the idempotency key.
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      // Hand the new error back to the chain: if it is retryable and attempts
      // remain, this interceptor sees it again with the incremented count.
      handler.next(retryError);
    }
  }

  int _attemptOf(RequestOptions options) {
    final value = options.extra[attemptKey];
    return value is int ? value : 0;
  }

  bool _isRetryable(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        return statusCode != null && retryableStatusCodes.contains(statusCode);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        // `unknown` covers a socket error the platform did not classify, but it
        // also covers a bug in a transformer. Repeating a bug is pointless, so
        // the benefit of the doubt goes to not retrying.
        return false;
    }
  }

  /// Full jitter: a random wait inside an exponentially growing window.
  Duration _delayFor(int attempt) {
    final window = baseDelay.inMilliseconds * pow(2, attempt).toInt();
    final capped = window > maxDelay.inMilliseconds
        ? maxDelay.inMilliseconds
        : window;
    return Duration(milliseconds: _random.nextInt(capped + 1));
  }
}
