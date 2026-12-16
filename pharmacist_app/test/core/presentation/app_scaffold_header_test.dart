import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const longTitle = 'مخزن النور الطبي الطويل جدا للتوريدات والمستلزمات';

  Future<void> pumpHeader(
    WidgetTester tester,
    double width, {
    Locale locale = AppLocalizationConfig.arabic,
    String title = longTitle,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const Text('root')),
        ),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).last)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => AppScaffold(
              title: title,
              body: const SizedBox.shrink(),
              onBack: () {},
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  Finder backTile() => find.descendant(
    of: find.byType(AppIconButton),
    matching: find.byType(Container),
  );

  for (final width in <double>[375, 360]) {
    testWidgets('title is screen-centered with a fitting back tile at $width', (
      tester,
    ) async {
      await pumpHeader(tester, width);

      expect(tester.takeException(), isNull);

      final titleRect = tester.getRect(find.text(longTitle));
      expect(titleRect.center.dx, closeTo(width / 2, 1.5));

      final tileRect = tester.getRect(backTile().first);
      expect(tileRect.width, AppDimensions.headerBackTileSize);
      expect(tileRect.height, AppDimensions.headerBackTileSize);
      // Arabic is RTL: the back tile leads from the right edge, inset by
      // the page padding plus half the tap-target slack (16 + 5). The
      // painted tile is 38 by owner visual choice; its slot is unchanged,
      // so the title stays screen-centered.
      expect(tileRect.right, closeTo(width - 21, 1.5));
      // The whole tile sits inside the header, and the header is tall
      // enough for the 48 tap target the button pads out to.
      final appBarRect = tester.getRect(find.byType(AppBar));
      expect(appBarRect.height, greaterThanOrEqualTo(48));
      expect(tileRect.top, greaterThanOrEqualTo(appBarRect.top));
      expect(tileRect.bottom, lessThanOrEqualTo(appBarRect.bottom));
      // A long title ellipsizes instead of running under the back tile.
      expect(titleRect.right, lessThanOrEqualTo(tileRect.left));

      final decoration =
          tester.widget<Container>(backTile().first).decoration
              as BoxDecoration;
      expect(decoration.borderRadius, AppRadius.allFull);
      expect(decoration.border, isNotNull);
    });
  }

  testWidgets('title stays centered in LTR at 375', (tester) async {
    await pumpHeader(
      tester,
      375,
      locale: const Locale('en'),
      title: 'A very long warehouse name for distribution',
    );

    final titleRect = tester.getRect(
      find.text('A very long warehouse name for distribution'),
    );
    expect(titleRect.center.dx, closeTo(375 / 2, 1.5));

    final tileRect = tester.getRect(backTile().first);
    expect(tileRect.left, closeTo(21, 1.5));
    expect(titleRect.left, greaterThanOrEqualTo(tileRect.right));
  });

  testWidgets('tapping the back tile still pops through onBack', (
    tester,
  ) async {
    var tapped = false;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const Text('root')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).last)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => AppScaffold(
              title: 'مخزن النور الطبي',
              body: const SizedBox.shrink(),
              onBack: () => tapped = true,
            ),
          ),
        );
    await tester.pumpAndSettle();

    await tester.tap(backTile().first);
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
