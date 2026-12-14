import 'package:dio/dio.dart';

import '../idempotency_key.dart';

/// Attaches `Idempotency-Key` to every request that changes server state.
///
/// **The key is generated once per logical request and stored on
/// `options.extra`, so a retry of the same request carries the same key.** That
/// is the entire point of the interceptor. A pharmacist accepts a warehouse
/// order, the response is lost to a dropped connection, the retry interceptor
/// sends it again — with the same key the backend recognises the second attempt
/// as the first one and the order is accepted once. With a fresh key it is
/// accepted twice, and the pharmacy owes for stock it did not order.
///
/// It must therefore run **before** the retry interceptor in the chain, and any
/// retry must re-enter through `dio.fetch(options)` with the original
/// [RequestOptions], never rebuild them.
///
/// GET is exempt: it changes nothing, and sending a key on it would invite the
/// backend to cache a read under a key the client invented.
class IdempotencyInterceptor extends Interceptor {
  const IdempotencyInterceptor();

  /// Header the backend reads.
  static const String headerName = 'Idempotency-Key';

  /// Where the key is kept so a retry can find it.
  static const String extraKey = 'idempotency_key';

  /// Methods that change state and so need a key.
  static const Set<String> _guardedMethods = <String>{
    'POST',
    'PUT',
    'PATCH',
    'DELETE',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_guardedMethods.contains(options.method.toUpperCase())) {
      handler.next(options);
      return;
    }

    // A caller that pinned its own key — a retry the user triggered from a
    // button, resuming the same logical operation — keeps it.
    final existing = options.extra[extraKey];
    final key = existing is String && existing.isNotEmpty
        ? existing
        : IdempotencyKey.generate();

    options.extra[extraKey] = key;
    options.headers[headerName] = key;

    handler.next(options);
  }
}
