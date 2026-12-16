import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/network/pagination/cursor_page.dart';

void main() {
  group('CursorPage', () {
    test('hasMore follows the cursor', () {
      expect(
        const CursorPage<int>(items: <int>[1], nextCursor: 'abc').hasMore,
        isTrue,
      );
      expect(const CursorPage<int>(items: <int>[1]).hasMore, isFalse);
      expect(const CursorPage<int>.empty().hasMore, isFalse);
    });

    test('followedBy appends the items and takes the NEWER cursor', () {
      // Keeping the older cursor would ask the backend for the same rows again.
      const first = CursorPage<int>(items: <int>[1, 2], nextCursor: 'page2');
      const second = CursorPage<int>(items: <int>[3, 4], nextCursor: 'page3');

      final combined = first.followedBy(second);

      expect(combined.items, <int>[1, 2, 3, 4]);
      expect(combined.nextCursor, 'page3');
    });

    test('followedBy with a last page clears the cursor', () {
      const first = CursorPage<int>(items: <int>[1], nextCursor: 'page2');
      const last = CursorPage<int>(items: <int>[2]);

      final combined = first.followedBy(last);

      expect(combined.items, <int>[1, 2]);
      expect(combined.hasMore, isFalse);
    });

    test('map transforms the items and keeps the cursor', () {
      const page = CursorPage<int>(items: <int>[1, 2], nextCursor: 'next');

      final mapped = page.map((item) => item * 10);

      expect(mapped.items, <int>[10, 20]);
      expect(mapped.nextCursor, 'next');
    });

    test('equality compares the items and the cursor', () {
      expect(
        const CursorPage<int>(items: <int>[1, 2], nextCursor: 'a'),
        const CursorPage<int>(items: <int>[1, 2], nextCursor: 'a'),
      );
      expect(
        const CursorPage<int>(items: <int>[1, 2], nextCursor: 'a'),
        isNot(const CursorPage<int>(items: <int>[1, 2], nextCursor: 'b')),
      );
      expect(
        const CursorPage<int>(items: <int>[1]),
        isNot(const CursorPage<int>(items: <int>[2])),
      );
    });

    test('an empty page is empty and final', () {
      const page = CursorPage<int>.empty();

      expect(page.isEmpty, isTrue);
      expect(page.isNotEmpty, isFalse);
      expect(page.nextCursor, isNull);
    });
  });

  group('PageRequest', () {
    test('the first page carries no cursor', () {
      const request = PageRequest.first();

      expect(request.cursor, isNull);
      expect(request.limit, PageRequest.defaultLimit);
    });

    test('after builds the next request from a page', () {
      const page = CursorPage<int>(items: <int>[1], nextCursor: 'page2');

      final next = PageRequest.after(page, limit: 50);

      expect(next, isNotNull);
      expect(next!.cursor, 'page2');
      expect(next.limit, 50);
    });

    test('after returns null on the last page, so a caller cannot loop', () {
      const page = CursorPage<int>(items: <int>[1]);

      expect(PageRequest.after(page), isNull);
    });

    test('equality compares the cursor and the limit', () {
      expect(const PageRequest(cursor: 'a'), const PageRequest(cursor: 'a'));
      expect(
        const PageRequest(cursor: 'a', limit: 10),
        isNot(const PageRequest(cursor: 'a')),
      );
    });
  });
}
