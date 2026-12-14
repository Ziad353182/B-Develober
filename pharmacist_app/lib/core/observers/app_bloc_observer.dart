import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/crash_reporter.dart';
import '../logging/app_logger.dart';

/// Watches every cubit and bloc in the app.
///
/// It records **which** state a component moved to and never **what** that
/// state contains. A pharmacist's state objects hold prescriptions, patient
/// names and order contents, and a log line with `toString()` of a state is a
/// medical record written to the device log — readable by anything with log
/// access, and attached to any crash report that captures recent output. So the
/// type name goes in the log and the payload does not.
///
/// Errors are a different matter: a cubit that throws is a bug, and it is
/// reported with its stack so it can be fixed.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._logger, this._crashReporter);

  final AppLogger _logger;
  final CrashReporter _crashReporter;

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    _logger.debug('Created ${bloc.runtimeType}');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    // Type names only. See the class comment.
    _logger.debug(
      '${bloc.runtimeType}: '
      '${change.currentState.runtimeType} -> ${change.nextState.runtimeType}',
    );
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    _logger.debug(
      '${bloc.runtimeType}: ${transition.event.runtimeType} '
      'caused ${transition.currentState.runtimeType} -> '
      '${transition.nextState.runtimeType}',
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _logger.error(
      'Unhandled error in ${bloc.runtimeType}',
      error: error,
      stackTrace: stackTrace,
    );
    // Not awaited: an observer is synchronous, and a report that fails must not
    // delay or break the state change that triggered it.
    unawaited(
      _crashReporter.recordError(
        error,
        stackTrace,
        reason: 'Unhandled error in ${bloc.runtimeType}',
      ),
    );
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    _logger.debug('Closed ${bloc.runtimeType}');
  }
}
