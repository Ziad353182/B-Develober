import '../logging/app_logger.dart';

/// Reports a non fatal error to a crash reporting service.
///
/// Declared as an interface so the core never depends on a vendor SDK, and so
/// tests can assert that something was reported without a network call.
///
/// What must never be reported, whatever a caller passes:
///
/// * request or response bodies, because they carry prescriptions and patient
///   details;
/// * access or refresh tokens, or any header that contains one;
/// * a patient's name, phone number, address or national identifier;
/// * the contents of an uploaded file.
///
/// Crash reporting is enabled without analytics: the app sends what is needed
/// to fix a crash and nothing that profiles the user. Breadcrumbs are short
/// identifiers and screen names, never content.
abstract interface class CrashReporter {
  /// Records a handled error together with the stack it came from.
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal,
  });

  /// Leaves a trail that is attached to the next report. Keep to screen names,
  /// route names and identifiers.
  Future<void> leaveBreadcrumb(String message);

  /// Associates reports with an opaque account identifier, so a support
  /// request can be matched to a crash. Never an email or a phone number.
  Future<void> setUserIdentifier(String? identifier);
}

/// The implementation used until the crash reporting SDK is wired in.
///
/// It writes to the logger, which keeps the call sites honest — a reported
/// error is visible in development — without pretending a service exists.
class LoggingCrashReporter implements CrashReporter {
  const LoggingCrashReporter(this._logger);

  final AppLogger _logger;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    _logger.error(
      reason == null
          ? 'Reported error (fatal: $fatal)'
          : 'Reported error: $reason (fatal: $fatal)',
      error: error,
      stackTrace: stackTrace,
    );
  }

  @override
  Future<void> leaveBreadcrumb(String message) async {
    _logger.debug('Breadcrumb: $message');
  }

  @override
  Future<void> setUserIdentifier(String? identifier) async {
    _logger.debug(
      identifier == null
          ? 'Crash reporting user identifier cleared'
          : 'Crash reporting user identifier set',
    );
  }
}
