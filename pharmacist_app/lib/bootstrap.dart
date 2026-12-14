import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/service_locator.dart';
import 'core/error/crash_reporter.dart';
import 'core/logging/app_logger.dart';
import 'core/observers/app_bloc_observer.dart';

/// Starts the application.
///
/// Framework and platform error handlers are installed before the first frame,
/// so no failure is swallowed. Both funnel into the logger and the crash
/// reporter, which are the two sinks the app has.
Future<void> bootstrap() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final logger = serviceLocator<AppLogger>();
  final crashReporter = serviceLocator<CrashReporter>();

  // Watches every cubit and bloc. Records which state was entered, never what
  // it contained: see `AppBlocObserver`.
  Bloc.observer = AppBlocObserver(logger, crashReporter);

  FlutterError.onError = (details) {
    logger.error(
      'Uncaught framework error',
      error: details.exception,
      stackTrace: details.stack,
    );
    unawaited(
      crashReporter.recordError(
        details.exception,
        details.stack,
        reason: 'Uncaught framework error',
        fatal: true,
      ),
    );
    FlutterError.presentError(details);
  };

  // Catches asynchronous errors that never reach the framework, which makes a
  // guarded zone unnecessary.
  binding.platformDispatcher.onError = (error, stackTrace) {
    logger.error(
      'Uncaught platform error',
      error: error,
      stackTrace: stackTrace,
    );
    unawaited(
      crashReporter.recordError(
        error,
        stackTrace,
        reason: 'Uncaught platform error',
        fatal: true,
      ),
    );
    return true;
  };

  runApp(const PharmacistApp());
}
