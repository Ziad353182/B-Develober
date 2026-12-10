import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/service_locator.dart';
import 'core/logging/app_logger.dart';

/// Starts the application.
///
/// Framework and platform error handlers are installed before the first
/// frame, so no failure is swallowed. Both funnel into the logger, which is
/// the single place a crash reporter is added later.
Future<void> bootstrap() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final logger = serviceLocator<AppLogger>();

  FlutterError.onError = (details) {
    logger.error(
      'Uncaught framework error',
      error: details.exception,
      stackTrace: details.stack,
    );
    FlutterError.presentError(details);
  };

  // Catches asynchronous errors that never reach the framework, which makes
  // a guarded zone unnecessary.
  binding.platformDispatcher.onError = (error, stackTrace) {
    logger.error(
      'Uncaught platform error',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };

  runApp(const PharmacistApp());
}
