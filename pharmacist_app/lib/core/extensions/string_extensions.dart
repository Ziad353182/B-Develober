/// String helpers used across features.
extension StringExtensions on String {
  /// The string with Arabic-Indic and extended Arabic-Indic digits replaced by
  /// Western ones.
  ///
  /// An Arabic keyboard produces `٠١٢٣٤٥٦٧٨٩`, and a Persian layout produces
  /// `۰۱۲۳۴۵۶۷۸۹`. `int.tryParse` accepts neither, so a quantity typed on an
  /// Arabic keyboard parses to `null` and the field reports a valid number as
  /// invalid. Run every numeric field's text through this before parsing it,
  /// and before sending it to the backend.
  String get withWesternDigits {
    if (isEmpty) {
      return this;
    }
    final buffer = StringBuffer();
    for (final rune in runes) {
      // The two blocks are contiguous, so the Western digit is the offset from
      // the block's zero.
      if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(0x0030 + (rune - 0x0660));
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(0x0030 + (rune - 0x06F0));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  /// Whether the string is empty once surrounding whitespace is removed.
  ///
  /// A field holding only spaces is empty as far as the user is concerned.
  bool get isBlank => trim().isEmpty;

  bool get isNotBlank => !isBlank;

  /// The string with no leading or trailing whitespace, or `null` when
  /// nothing is left. Handy for an optional field that must be omitted from a
  /// payload rather than sent as `""`.
  String? get trimmedOrNull {
    final trimmed = trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// The string shortened to [maxLength] with an ellipsis, for a log line or a
  /// single-line label that must not wrap.
  ///
  /// Not a substitute for `TextOverflow.ellipsis`: use that in the UI, where
  /// the renderer knows the actual width.
  String truncate(int maxLength) {
    if (length <= maxLength) {
      return this;
    }
    return '${substring(0, maxLength)}…';
  }

  /// The first letter of each of the first two words, for an avatar placeholder.
  ///
  /// Works on Arabic as well, where there is no case to fold.
  String get initials {
    final words = trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    if (words.isEmpty) {
      return '';
    }
    return words
        .take(2)
        .map((word) => word.substring(0, 1))
        .join()
        .toUpperCase();
  }
}
