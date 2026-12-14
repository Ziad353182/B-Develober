import 'package:material_ui/material_ui.dart';

import '../logging/app_logger.dart';

/// Reacts to the app being backgrounded and brought forward again.
///
/// Three things in this product depend on it:
///
/// * a permission the pharmacist granted in the system settings only becomes
///   visible to the app on resume, so a screen waiting on one has to re-check;
/// * the force-update gate and the session are both worth revalidating after a
///   long pause, because the app may have been in the background for days;
/// * an in-flight upload is the user's work, and the app should not assume it
///   survived.
///
/// It owns no policy of its own: callers register what they want to happen, so
/// the lifecycle wiring stays in one place and the behaviour stays with the
/// feature that needs it.
class AppLifecycleObserver with WidgetsBindingObserver {
  AppLifecycleObserver(this._logger);

  final AppLogger _logger;

  final List<VoidCallback> _onResume = <VoidCallback>[];
  final List<VoidCallback> _onPause = <VoidCallback>[];

  AppLifecycleState? _lastState;

  /// When the app was last backgrounded, so a caller can decide whether the
  /// pause was long enough to matter.
  DateTime? _pausedAt;

  /// Starts listening. Call once, after the binding is initialised.
  void attach() => WidgetsBinding.instance.addObserver(this);

  /// Stops listening and drops every callback.
  void detach() {
    WidgetsBinding.instance.removeObserver(this);
    _onResume.clear();
    _onPause.clear();
  }

  /// Runs [callback] each time the app comes to the foreground.
  void addResumeListener(VoidCallback callback) => _onResume.add(callback);

  /// Runs [callback] each time the app leaves the foreground.
  void addPauseListener(VoidCallback callback) => _onPause.add(callback);

  void removeResumeListener(VoidCallback callback) =>
      _onResume.remove(callback);

  void removePauseListener(VoidCallback callback) => _onPause.remove(callback);

  /// How long the app spent in the background, or `null` if it has not been
  /// backgrounded in this run.
  Duration? get timeInBackground {
    final pausedAt = _pausedAt;
    return pausedAt == null ? null : DateTime.now().difference(pausedAt);
  }

  AppLifecycleState? get lastState => _lastState;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    _logger.debug('Lifecycle: ${state.name}');

    switch (state) {
      case AppLifecycleState.resumed:
        // Only on a real return from the background: `resumed` also fires on
        // the first frame, and running the resume work then would duplicate
        // whatever startup already did.
        if (_pausedAt != null) {
          for (final callback in List<VoidCallback>.of(_onResume)) {
            callback();
          }
        }
        _pausedAt = null;
      case AppLifecycleState.paused:
        _pausedAt = DateTime.now();
        for (final callback in List<VoidCallback>.of(_onPause)) {
          callback();
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        break;
    }

    _lastState = state;
  }
}
