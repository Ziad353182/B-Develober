/// What the app should do about the version it is running.
enum VersionGateDecision {
  /// Nothing. The installed version is at or above the required minimum.
  upToDate,

  /// A newer version exists but this one still works. Prompt, and let the
  /// pharmacist carry on if they decline.
  optionalUpdate,

  /// This version is below the required minimum. Block the app until it is
  /// updated: a build the backend no longer supports will fail in ways the user
  /// cannot interpret, and in a pharmacy a wrong answer is worse than none.
  forcedUpdate,
}

/// Compares the running version against the versions the backend requires.
///
/// Pure, with no knowledge of where the requirement comes from. **The endpoint
/// that supplies the minimum is not defined yet** — the API contract is still
/// owed — so nothing here fetches anything. Call it with values from whatever
/// the contract turns out to be.
///
/// The comparison is dotted-numeric, segment by segment: `1.10.0` is newer than
/// `1.9.9`, which a string comparison gets wrong. A missing segment is zero, so
/// `1.2` equals `1.2.0`. A segment that is not a number makes the whole version
/// unusable, and an unusable *installed* version is treated as too old — the
/// safe direction, because the alternative is letting an unidentifiable build
/// past a gate that exists to stop exactly that.
abstract final class VersionGate {
  static VersionGateDecision evaluate({
    required String installedVersion,
    required String minimumSupportedVersion,
    String? latestVersion,
  }) {
    if (compare(installedVersion, minimumSupportedVersion) < 0) {
      return VersionGateDecision.forcedUpdate;
    }
    if (latestVersion != null && compare(installedVersion, latestVersion) < 0) {
      return VersionGateDecision.optionalUpdate;
    }
    return VersionGateDecision.upToDate;
  }

  /// Negative when [a] is older than [b], zero when equal, positive when newer.
  ///
  /// Any build metadata after `+` or `-` is ignored: `1.2.3+57` and `1.2.3` are
  /// the same release as far as a support window is concerned.
  static int compare(String a, String b) {
    final left = _segments(a);
    final right = _segments(b);

    // An unparseable installed version sorts below everything, so the gate
    // closes rather than opens.
    if (left == null) {
      return right == null ? 0 : -1;
    }
    if (right == null) {
      return 1;
    }

    final length = left.length > right.length ? left.length : right.length;
    for (var index = 0; index < length; index++) {
      final leftSegment = index < left.length ? left[index] : 0;
      final rightSegment = index < right.length ? right[index] : 0;
      if (leftSegment != rightSegment) {
        return leftSegment < rightSegment ? -1 : 1;
      }
    }
    return 0;
  }

  /// The numeric segments of [version], or `null` when it is not a version.
  static List<int>? _segments(String version) {
    final core = version.trim().split(RegExp('[+-]')).first;
    if (core.isEmpty) {
      return null;
    }
    final segments = <int>[];
    for (final part in core.split('.')) {
      final value = int.tryParse(part);
      if (value == null || value < 0) {
        return null;
      }
      segments.add(value);
    }
    return segments;
  }
}
