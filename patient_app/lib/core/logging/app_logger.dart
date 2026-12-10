import 'dart:developer' as developer;

/// Severity levels understood by [AppLogger].
enum LogLevel { debug, info, warning, error }

/// Contract for application wide logging.
///
/// Features depend on this abstraction rather than on a concrete logging
/// package, so the sink can later be pointed at a crash reporting service
/// without touching call sites.
abstract interface class AppLogger {
  void debug(String message, {Object? context});
  void info(String message, {Object? context});
  void warning(String message, {Object? error, StackTrace? stackTrace});
  void error(String message, {Object? error, StackTrace? stackTrace});
}

/// Logger backed by `dart:developer`, which is stripped from release output
/// by the Dart compiler and never writes to stdout in production.
class ConsoleAppLogger implements AppLogger {
  const ConsoleAppLogger({required this.isVerbose});

  /// Whether debug level messages are emitted. Off outside development.
  final bool isVerbose;

  static const String _loggerName = 'app';

  @override
  void debug(String message, {Object? context}) {
    if (!isVerbose) {
      return;
    }
    _log(LogLevel.debug, message, context: context);
  }

  @override
  void info(String message, {Object? context}) {
    _log(LogLevel.info, message, context: context);
  }

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.warning, message, error: error, stackTrace: stackTrace);
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, error: error, stackTrace: stackTrace);
  }

  void _log(
    LogLevel level,
    String message, {
    Object? context,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final buffer = StringBuffer(message);
    if (context != null) {
      buffer.write(' | context: $context');
    }
    developer.log(
      buffer.toString(),
      name: '$_loggerName.${level.name}',
      level: _severityOf(level),
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Maps a [LogLevel] onto the severity scale used by `dart:developer`.
  int _severityOf(LogLevel level) => switch (level) {
    LogLevel.debug => 500,
    LogLevel.info => 800,
    LogLevel.warning => 900,
    LogLevel.error => 1000,
  };
}
