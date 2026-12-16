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
  ScaffoldMessengerState? _messenger;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _subscription = widget.networkStatus.onStatusChange.listen(_onStatus);
    unawaited(_checkInitial());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    if (_shown) {
      _messenger?.removeCurrentSnackBar();
    }
    super.dispose();
  }

  Future<void> _checkInitial() async {
    final connected = await widget.networkStatus.isConnected;
    if (!mounted || connected) {
      return;
    }
    _showOffline();
  }

  void _onStatus(bool connected) {
    if (!mounted) {
      return;
    }
    if (connected) {
      _hideOffline();
    } else {
      _showOffline();
    }
  }

  void _showOffline() {
    // A repeated offline event must not stack a second toast.
    if (_shown) {
      return;
    }
    _shown = true;
    AppSnackBar.offline(context, context.l10n.stateOfflineTitle);
  }

  void _hideOffline() {
    if (!_shown) {
      return;
    }
    _shown = false;
    AppSnackBar.hide(context);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
