import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Reports whether the device has a network path.
///
/// **A path is not proof of reachability.** The platform says "connected" for
/// a Wi-Fi network behind a captive portal, for a mobile connection with no
/// data left, and for a VPN that is up but routes nowhere. So this answers one
/// question only — is it worth attempting a request — and the answer to "did
/// the request work" is the request.
///
/// Use it to choose the wording of a failure the app already has (offline
/// rather than generic), and to retry when the device comes back. Do not use it
/// as a gate in front of every call: a pre-flight check that says "no" when the
/// network is fine is a screen the pharmacist cannot get past.
abstract interface class NetworkStatus {
  /// A best-effort answer for right now.
  Future<bool> get isConnected;

  /// Emits on every change of the path. Does not emit for a change in whether
  /// the backend is actually answering.
  Stream<bool> get onStatusChange;

  /// Releases the platform subscription.
  Future<void> dispose();
}

/// [NetworkStatus] backed by `connectivity_plus`.
class ConnectivityNetworkStatus implements NetworkStatus {
  ConnectivityNetworkStatus([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final StreamController<bool> _controller = StreamController<bool>.broadcast(
    sync: true,
  );

  @override
  Future<bool> get isConnected async =>
      _hasPath(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get onStatusChange {
    _subscription ??= _connectivity.onConnectivityChanged.listen(
      (results) => _controller.add(_hasPath(results)),
      // A platform channel failure must not take the stream down: the app
      // behaves as if it were connected, which is the safe default — it tries.
      onError: (_) => _controller.add(true),
    );
    return _controller.stream;
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    await _controller.close();
  }

  /// `connectivity_plus` reports a list because a device can hold several
  /// interfaces at once. Anything other than `none` counts as a path.
  bool _hasPath(List<ConnectivityResult> results) =>
      results.isNotEmpty &&
      results.any((result) => result != ConnectivityResult.none);
}

/// Reports that a path exists, always.
///
/// For tests and for the rare build where the plugin is unavailable. Named so
/// that reading it in the composition root makes the behaviour obvious.
class AlwaysConnectedNetworkStatus implements NetworkStatus {
  const AlwaysConnectedNetworkStatus();

  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChange => const Stream<bool>.empty();

  @override
  Future<void> dispose() async {}
}
