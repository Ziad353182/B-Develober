/// Animation and timing constants.
///
/// Collected so motion reads as one system, and so the two durations that are
/// behaviour rather than decoration — the search debounce and the snack bar
/// dwell — are stated where a reviewer can find them.
abstract final class AppDurations {
  /// Colour and opacity changes on a control the finger is on.
  static const Duration fast = Duration(milliseconds: 150);

  /// The default for anything that moves rather than merely recolours.
  static const Duration medium = Duration(milliseconds: 250);

  /// Sheets, dialogs and page transitions.
  static const Duration slow = Duration(milliseconds: 350);

  /// One pass of the loading skeleton's highlight.
  static const Duration shimmer = Duration(milliseconds: 1400);

  /// One pass of the branded loading animation, from the first medicine
  /// leaving its place to the last one landing in the basket.
  static const Duration loadingLoop = Duration(milliseconds: 2600);

  /// How long a search field waits after the last keystroke before it asks the
  /// backend. Short enough to feel immediate, long enough that typing a word
  /// is one request rather than one per letter.
  static const Duration searchDebounce = Duration(milliseconds: 400);

  /// How long a snack bar stays — long enough to read a sentence of Arabic.
  /// Material's own default is the same four seconds, so `AppSnackBar` does not
  /// pass it; this constant is here for anything that shows a timed message of
  /// its own and should match.
  static const Duration snackBar = Duration(seconds: 4);
}
