/// Date arithmetic the features share.
///
/// Every comparison here is on local time. The backend sends UTC, so convert
/// once at the boundary — a date compared in UTC puts anything after 2am Cairo
/// time on the wrong day.
extension DateTimeExtensions on DateTime {
  /// Midnight at the start of this day, used to compare two dates while
  /// ignoring the time.
  DateTime get startOfDay => DateTime(year, month, day);

  /// The last microsecond of this day.
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999, 999);

  /// Whether [other] falls on the same calendar day.
  bool isSameDayAs(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Whether this is today, by the device clock.
  bool get isToday => isSameDayAs(DateTime.now());

  bool get isYesterday =>
      isSameDayAs(DateTime.now().subtract(const Duration(days: 1)));

  bool get isTomorrow =>
      isSameDayAs(DateTime.now().add(const Duration(days: 1)));

  bool get isInPast => isBefore(DateTime.now());

  /// How long until this moment, never negative.
  ///
  /// Clamping at zero is the point. The 48 hour objection window on a dispute
  /// is shown as a countdown, and a window that has closed must read as "no
  /// time left", not as a negative duration that formats into nonsense. The
  /// server decides whether the window is actually closed; this only decides
  /// what the pharmacist sees.
  Duration get remaining {
    final difference = this.difference(DateTime.now());
    return difference.isNegative ? Duration.zero : difference;
  }

  /// Whether this moment has passed, including the moment itself.
  bool get hasElapsed => remaining == Duration.zero;
}
