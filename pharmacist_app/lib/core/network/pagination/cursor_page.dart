/// One page of a cursor-paginated list.
///
/// Cursor rather than offset, because the lists this app pages through change
/// while the pharmacist is reading them. With `?page=2`, a new warehouse order
/// arriving between two requests shifts every row down one, and page two
/// repeats the last row of page one. A cursor points at a position in the
/// result, so what has already been read stays read.
///
/// **No JSON here.** The field names the backend uses are not defined yet, so
/// the data source for each endpoint builds a [CursorPage] from whatever that
/// contract turns out to be. This type is the shape the app works with, not a
/// model of a response.
class CursorPage<T> {
  const CursorPage({required this.items, this.nextCursor});

  /// An empty page with nothing after it. For an initial state, and for a
  /// request that was cancelled before it returned anything.
  const CursorPage.empty() : items = const [], nextCursor = null;

  final List<T> items;

  /// Opaque pointer at the next page, or `null` on the last one.
  ///
  /// Opaque means opaque: never parse it, sort by it or construct one.
  final String? nextCursor;

  /// Whether asking for more is worth doing.
  bool get hasMore => nextCursor != null;

  bool get isEmpty => items.isEmpty;

  bool get isNotEmpty => items.isNotEmpty;

  /// This page's items followed by [next]'s, carrying [next]'s cursor.
  ///
  /// What a list cubit does when the user reaches the bottom. The cursor comes
  /// from the newer page: keeping this page's would ask for the same rows again.
  CursorPage<T> followedBy(CursorPage<T> next) => CursorPage<T>(
    items: <T>[...items, ...next.items],
    nextCursor: next.nextCursor,
  );

  /// Transforms the items, keeping the cursor as it is.
  CursorPage<R> map<R>(R Function(T item) transform) => CursorPage<R>(
    items: items.map(transform).toList(growable: false),
    nextCursor: nextCursor,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CursorPage<T> &&
          other.nextCursor == nextCursor &&
          _sameItems(other.items);

  @override
  int get hashCode => Object.hash(nextCursor, Object.hashAll(items));

  bool _sameItems(List<T> other) {
    if (other.length != items.length) {
      return false;
    }
    for (var index = 0; index < items.length; index++) {
      if (items[index] != other[index]) {
        return false;
      }
    }
    return true;
  }
}

/// What to ask for.
///
/// A value type so a repository takes one `PageRequest` rather than several
/// positional arguments that are easy to pass in the wrong order.
class PageRequest {
  const PageRequest({this.cursor, this.limit = defaultLimit});

  /// The first page: no cursor.
  const PageRequest.first({this.limit = defaultLimit}) : cursor = null;

  /// Rows per page. Enough to fill a phone screen twice over, so the next
  /// request starts before the user reaches the bottom.
  static const int defaultLimit = 20;

  /// `null` for the first page; otherwise the previous page's `nextCursor`.
  final String? cursor;

  final int limit;

  /// The request for the page after [page], or `null` when there is none.
  static PageRequest? after<T>(CursorPage<T> page, {int limit = defaultLimit}) {
    final cursor = page.nextCursor;
    return cursor == null ? null : PageRequest(cursor: cursor, limit: limit);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PageRequest && other.cursor == cursor && other.limit == limit;

  @override
  int get hashCode => Object.hash(cursor, limit);
}
