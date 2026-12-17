import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../network/network_status.dart';
import 'app_snack_bar.dart';

/// Shows the offline toast while the device has no network path and clears
/// it when the path returns.
///
/// Mounted once at the app root, below the [ScaffoldMessenger] `MaterialApp`
/// provides. The initial state is asked for directly as well as listened to:
/// a change stream says nothing about the moment the app starts, and an app
/// launched in a dead zone should say so immediately.
class OfflineToastListener extends StatefulWidget {
  const OfflineToastListener({
    required this.networkStatus,
    required this.child,
    super.key,
  });

  final NetworkStatus networkStatus;
  final Widget child;

  @override
  State<OfflineToastListener> createState() => _OfflineToastListenerState();
}

class _OfflineToastListenerState extends State<OfflineToastListener> {
  StreamSubscription<bool>? _subscription;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _toast;

  /// Bumped whenever a newer answer arrives, so a slow initial check cannot
  /// overwrite a status event that came after it was started.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(covariant OfflineToastListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.networkStatus != widget.networkStatus) {
      unawaited(_subscription?.cancel());
      _subscribe();
    }
  }

  void _subscribe() {
    _subscription = widget.networkStatus.onStatusChange.listen(_onStatus);
    unawaited(_checkInitial());
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    final toast = _toast;
    _toast = null;
    toast?.close();
    super.dispose();
  }

  Future<void> _checkInitial() async {
    final generation = ++_generation;
    final connected = await widget.networkStatus.isConnected;
    if (!mounted || generation != _generation) {
      return;
    }
    if (connected) {
      _hideOffline();
    } else {
      _showOffline();
    }
  }

  void _onStatus(bool connected) {
    if (!mounted) {
      return;
    }
    _generation++;
    if (connected) {
      _hideOffline();
    } else {
      _showOffline();
    }
  }

  void _showOffline() {
    // A repeated offline event must not stack a second toast.
    if (_toast != null) {
      return;
    }
    final controller = AppSnackBar.offline(
      context,
      context.l10n.stateOfflineTitle,
    );
    _toast = controller;
    controller.closed.then((_) {
      // Only forget our own toast: another snack bar may have replaced it.
      if (identical(_toast, controller)) {
        _toast = null;
      }
    });
  }

  void _hideOffline() {
    final toast = _toast;
    _toast = null;
    toast?.close();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
