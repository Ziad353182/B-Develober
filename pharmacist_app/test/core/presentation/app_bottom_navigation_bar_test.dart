import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

Widget _bar({
  AppBottomNavDestination selected =
      AppBottomNavDestination.prescriptionRequest,
  int? cartBadgeCount,
  int? prescriptionBadgeCount,
  ValueChanged<AppBottomNavDestination>? onSelected,
}) => testHarness(
  AppBottomNavigationBar(
    selectedDestination: selected,
    cartBadgeCount: cartBadgeCount,
    prescriptionBadgeCount: prescriptionBadgeCount,
    onDestinationSelected: onSelected ?? (_) {},
  ),
);

/// The raised circle: the only circular container in the bar.
Finder _circle() => find.byWidgetPredicate((widget) {
  if (widget is! Container) {
    return false;
  }
  final decoration = widget.decoration;
  return decoration is BoxDecoration && decoration.shape == BoxShape.circle;
});

/// Centre x of a destination in RTL at [width]: reading order starts at
/// the right edge, so home sits in the last quarter.
double _expectedCentreX(AppBottomNavDestination destination, double width) {
  final visualIndex =
      AppBottomNavDestination.values.length - 1 - destination.index;
  return width * (visualIndex + 0.5) / AppBottomNavDestination.values.length;
}

Future<void> _pumpBarAtWidth(
  WidgetTester tester,
  double width, {
  AppBottomNavDestination selected =
      AppBottomNavDestination.prescriptionRequest,
  int? cartBadgeCount,
  int? prescriptionBadgeCount,
  ValueChanged<AppBottomNavDestination>? onSelected,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 800);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(
    _bar(
      selected: selected,
      cartBadgeCount: cartBadgeCount,
      prescriptionBadgeCount: prescriptionBadgeCount,
      onSelected: onSelected,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('labels and order', () {
    testWidgets('renders the four destinations in Arabic', (tester) async {
      await tester.pumpWidget(_bar());

      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('السلة'), findsOneWidget);
      expect(find.text('طلب روشتة'), findsOneWidget);
      expect(find.text('حسابي'), findsOneWidget);
    });

    testWidgets('orders destinations right to left in Arabic', (tester) async {
      await tester.pumpWidget(_bar());

      final home = tester.getCenter(find.text('الرئيسية')).dx;
      final cart = tester.getCenter(find.text('السلة')).dx;
      final prescription = tester.getCenter(find.text('طلب روشتة')).dx;
      final account = tester.getCenter(find.text('حسابي')).dx;

      expect(home, greaterThan(cart));
      expect(cart, greaterThan(prescription));
      expect(prescription, greaterThan(account));
    });

    testWidgets('renders the four destinations in English', (tester) async {
      await tester.pumpWidget(
        testHarness(
          AppBottomNavigationBar(
            selectedDestination: AppBottomNavDestination.home,
            onDestinationSelected: (_) {},
          ),
          locale: const Locale('en'),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Cart'), findsOneWidget);
      expect(find.text('Prescription request'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
    });

    testWidgets('draws each destination glyph', (tester) async {
      await tester.pumpWidget(_bar());

      expect(findAppIcon(AppIcons.home), findsOneWidget);
      expect(findAppIcon(AppIcons.cart), findsOneWidget);
      expect(findAppIcon(AppIcons.prescription), findsOneWidget);
      expect(findAppIcon(AppIcons.profile), findsOneWidget);
    });
  });

  group('badges', () {
    testWidgets('shows the counts it is given', (tester) async {
      await tester.pumpWidget(
        _bar(cartBadgeCount: 4, prescriptionBadgeCount: 10),
      );

      expect(find.text('4'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('shows no badge without a count', (tester) async {
      await tester.pumpWidget(_bar());

      expect(find.text('0'), findsNothing);
      expect(find.text('4'), findsNothing);
    });

    testWidgets('shows no badge for a zero count', (tester) async {
      await tester.pumpWidget(
        _bar(cartBadgeCount: 0, prescriptionBadgeCount: 0),
      );

      expect(find.text('0'), findsNothing);
    });

    testWidgets('caps a large count', (tester) async {
      await tester.pumpWidget(
        _bar(cartBadgeCount: 140, prescriptionBadgeCount: 10),
      );

      expect(find.text('99+'), findsOneWidget);
      expect(find.text('140'), findsNothing);
      expect(find.text('10'), findsOneWidget);
    });

    // Reference pixels: the circle badge is inset inside the disc at its
    // top corner (6 from the disc edge, 4 below its top); a row badge
    // overlaps its icon top corner (5 past the icon edge, 4 above it).
    testWidgets('badges sit at the reference corners', (tester) async {
      await _pumpBarAtWidth(
        tester,
        375,
        cartBadgeCount: 4,
        prescriptionBadgeCount: 10,
      );

      final badgeContainers = find.byWidgetPredicate((widget) {
        if (widget is! Container) {
          return false;
        }
        final decoration = widget.decoration;
        return decoration is BoxDecoration &&
            decoration.color == AppColors.actionSecondary;
      });
      expect(badgeContainers, findsNWidgets(2));

      final circleRect = tester.getRect(_circle());
      final circleBadge = tester.getRect(
        find.ancestor(of: find.text('10'), matching: badgeContainers),
      );
      expect(circleRect.right - circleBadge.right, closeTo(6, 1));
      expect(circleBadge.top - circleRect.top, closeTo(4, 1));
      expect(circleBadge.height, 18);

      final cartIconRect = tester.getRect(findAppIcon(AppIcons.cart));
      final cartBadge = tester.getRect(
        find.ancestor(of: find.text('4'), matching: badgeContainers),
      );
      expect(cartBadge.right - cartIconRect.right, closeTo(5, 1));
      expect(cartIconRect.top - cartBadge.top, closeTo(4, 1));
      expect(cartBadge.height, 18);
    });
  });

  group('selection and taps', () {
    testWidgets('emphasises the selected label only', (tester) async {
      await tester.pumpWidget(_bar(selected: AppBottomNavDestination.home));

      final home = tester.widget<Text>(find.text('الرئيسية'));
      final cart = tester.widget<Text>(find.text('السلة'));

      expect(home.style?.fontWeight, AppFontWeight.semiBold);
      expect(home.style?.color, AppColors.textAccent);
      expect(cart.style?.fontWeight, AppFontWeight.regular);
      expect(cart.style?.color, isNot(AppColors.textAccent));
    });

    testWidgets('reports the tapped destination', (tester) async {
      final tapped = <AppBottomNavDestination>[];

      await tester.pumpWidget(_bar(onSelected: tapped.add));

      await tester.tap(find.text('السلة'));
      await tester.pump();
      await tester.tap(find.text('طلب روشتة'));
      await tester.pump();
      await tester.tap(find.text('الرئيسية'));
      await tester.pump();
      await tester.tap(find.text('حسابي'));
      await tester.pump();

      expect(tapped, <AppBottomNavDestination>[
        AppBottomNavDestination.cart,
        AppBottomNavDestination.prescriptionRequest,
        AppBottomNavDestination.home,
        AppBottomNavDestination.account,
      ]);
    });
  });

  group('raised circle follows the selection', () {
    testWidgets('circle sits on each selected destination in RTL', (
      tester,
    ) async {
      await _pumpBarAtWidth(tester, 375);

      for (final destination in AppBottomNavDestination.values) {
        await tester.pumpWidget(_bar(selected: destination));
        await tester.pumpAndSettle();

        final centre = tester.getCenter(_circle());
        expect(
          centre.dx,
          closeTo(_expectedCentreX(destination, 375), 1),
          reason: 'circle centre x for $destination',
        );
        expect(centre.dy, closeTo(20, 2), reason: 'circle centre y');
        expect(tester.getSize(_circle()), const Size(40, 40));
      }
    });

    testWidgets('circle animates to the new item instead of snapping', (
      tester,
    ) async {
      await _pumpBarAtWidth(
        tester,
        375,
        selected: AppBottomNavDestination.home,
      );

      await tester.pumpWidget(_bar(selected: AppBottomNavDestination.account));
      await tester.pump(const Duration(milliseconds: 75));

      final midFlight = tester.getCenter(_circle()).dx;
      expect(midFlight, greaterThan(250));
      expect(
        midFlight,
        lessThan(_expectedCentreX(AppBottomNavDestination.home, 375)),
      );

      await tester.pumpAndSettle();
      expect(
        tester.getCenter(_circle()).dx,
        closeTo(_expectedCentreX(AppBottomNavDestination.account, 375), 1),
      );
    });

    testWidgets('badge moves with its item into and out of the circle', (
      tester,
    ) async {
      await _pumpBarAtWidth(
        tester,
        375,
        selected: AppBottomNavDestination.cart,
        cartBadgeCount: 4,
        prescriptionBadgeCount: 10,
      );

      final circleCentre = tester.getCenter(_circle());
      final cartBadge = tester.getCenter(find.text('4'));
      expect((cartBadge.dx - circleCentre.dx).abs(), lessThan(40));
      expect(cartBadge.dy, lessThan(circleCentre.dy));

      final prescriptionBadge = tester.getCenter(find.text('10'));
      final prescriptionLabel = tester.getCenter(find.text('طلب روشتة')).dx;
      expect((prescriptionBadge.dx - prescriptionLabel).abs(), lessThan(35));

      await tester.pumpWidget(
        _bar(cartBadgeCount: 4, prescriptionBadgeCount: 10),
      );
      await tester.pumpAndSettle();

      final newCircleCentre = tester.getCenter(_circle());
      final prescriptionBadgeOnCircle = tester.getCenter(find.text('10'));
      expect(
        (prescriptionBadgeOnCircle.dx - newCircleCentre.dx).abs(),
        lessThan(40),
      );
      expect(prescriptionBadgeOnCircle.dy, lessThan(newCircleCentre.dy));

      final cartBadgeInRow = tester.getCenter(find.text('4'));
      final cartLabel = tester.getCenter(find.text('السلة')).dx;
      expect((cartBadgeInRow.dx - cartLabel).abs(), lessThan(35));
    });

    testWidgets('tapping the raised circle reports its destination', (
      tester,
    ) async {
      final tapped = <AppBottomNavDestination>[];
      await _pumpBarAtWidth(
        tester,
        375,
        selected: AppBottomNavDestination.home,
        onSelected: tapped.add,
      );

      await tester.tapAt(tester.getCenter(_circle()));
      await tester.pump();

      expect(tapped, <AppBottomNavDestination>[AppBottomNavDestination.home]);
    });
  });

  group('Figma sizes', () {
    testWidgets('matches the measured sizes at 375 wide', (tester) async {
      await _pumpBarAtWidth(
        tester,
        375,
        cartBadgeCount: 4,
        prescriptionBadgeCount: 10,
      );

      final bar = tester.getSize(find.byType(AppBottomNavigationBar));
      expect(bar.width, closeTo(375, 1));
      // 11 offset + 66 white bar = the 77 instance, no system inset here.
      expect(bar.height, closeTo(77, 1));
      expect(tester.getSize(_circle()), const Size(40, 40));

      final circleDecoration =
          tester.widget<Container>(_circle()).decoration as BoxDecoration;
      expect(circleDecoration.color, AppColors.actionPrimary);

      final circleIcon = tester.widget<AppIcon>(
        findAppIcon(AppIcons.prescription),
      );
      expect(circleIcon.size, AppDimensions.iconMd);
      expect(
        tester.widget<AppIcon>(findAppIcon(AppIcons.cart)).size,
        AppDimensions.iconMd,
      );

      final selectedLabel = tester.widget<Text>(find.text('طلب روشتة'));
      expect(selectedLabel.style?.fontSize, AppFontSize.captionLarge);
      expect(selectedLabel.style?.height, closeTo(18 / 12, 0.01));
      expect(selectedLabel.style?.fontWeight, AppFontWeight.semiBold);
      expect(selectedLabel.style?.color, AppColors.textAccent);

      final unselectedLabel = tester.widget<Text>(find.text('السلة'));
      expect(unselectedLabel.style?.fontSize, AppFontSize.captionLarge);
      expect(unselectedLabel.style?.height, closeTo(18 / 12, 0.01));
      expect(unselectedLabel.style?.fontWeight, AppFontWeight.regular);
      expect(unselectedLabel.style?.color, AppColors.textLightGrey);

      expect(
        find.byWidgetPredicate((widget) {
          if (widget is! Container) {
            return false;
          }
          final decoration = widget.decoration;
          return decoration is BoxDecoration &&
              decoration.color == AppColors.actionSecondary;
        }),
        findsNWidgets(2),
      );
    });

    testWidgets('scales to narrow and wide widths without overflow', (
      tester,
    ) async {
      for (final width in <double>[320, 600]) {
        await _pumpBarAtWidth(
          tester,
          width,
          selected: AppBottomNavDestination.account,
          cartBadgeCount: 4,
          prescriptionBadgeCount: 10,
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getCenter(_circle()).dx,
          closeTo(_expectedCentreX(AppBottomNavDestination.account, width), 1),
          reason: 'circle centre x at width $width',
        );
        expect(find.text('طلب روشتة'), findsOneWidget);
        final bar = tester.getSize(find.byType(AppBottomNavigationBar));
        final labelCentre = tester.getCenter(find.text('طلب روشتة'));
        expect(labelCentre.dx, greaterThan(0));
        expect(labelCentre.dx, lessThan(bar.width));
      }
    });

    testWidgets('no overflow for any selection at narrow and wide widths', (
      tester,
    ) async {
      for (final width in <double>[320, 600]) {
        for (final destination in AppBottomNavDestination.values) {
          await _pumpBarAtWidth(
            tester,
            width,
            selected: destination,
            cartBadgeCount: 4,
            prescriptionBadgeCount: 10,
          );

          expect(tester.takeException(), isNull);
          expect(
            tester.getCenter(_circle()).dx,
            closeTo(_expectedCentreX(destination, width), 1),
            reason: 'circle centre x for $destination at width $width',
          );
        }
      }
    });
  });

  group('notch gap ring', () {
    testWidgets('empty gap separates circle from bar on both sides', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(375, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        testHarness(
          const RepaintBoundary(
            key: Key('nav-capture'),
            child: AppBottomNavigationBar(
              selectedDestination: AppBottomNavDestination.prescriptionRequest,
              onDestinationSelected: _ignoreDestination,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final centreX = _expectedCentreX(
        AppBottomNavDestination.prescriptionRequest,
        375,
      );
      const centreY = 20.0;
      const topY = 11.0;

      bool isGreen(List<int> px) =>
          (px[0] - 45).abs() < 30 &&
          (px[1] - 124).abs() < 30 &&
          (px[2] - 119).abs() < 30;
      bool isWhite(List<int> px) => px[0] > 250 && px[1] > 250 && px[2] > 248;

      final samples = <String, List<int>>{};
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('nav-capture')),
        );
        final image = await boundary.toImage(pixelRatio: 1);
        final data = await image.toByteData();
        final bytes = data!.buffer.asUint8List();

        List<int> pixelAt(double x, double y) {
          final index = (y.round() * image.width + x.round()) * 4;
          return bytes.sublist(index, index + 4);
        }

        List<int> pixelAroundCircle(double radius, double dx, double dy) =>
            pixelAt(centreX + radius * dx, centreY + radius * dy);

        // Inside the disc (radius 20): samples around the lower half.
        samples['disc west'] = pixelAroundCircle(18, -1, 0);
        samples['disc bottom'] = pixelAroundCircle(18, 0, 1);
        samples['disc down-right'] = pixelAroundCircle(18, 0.707, 0.707);
        // Just outside the disc: the design leaves an empty gap ring here
        // instead of white bar body touching the circle.
        samples['gap west'] = pixelAroundCircle(22.5, -1, 0);
        samples['gap east'] = pixelAroundCircle(22.5, 1, 0);
        samples['gap down-left'] = pixelAroundCircle(22.5, -0.707, 0.707);
        samples['gap down-right'] = pixelAroundCircle(22.5, 0.707, 0.707);
        samples['gap bottom'] = pixelAroundCircle(22.5, 0, 1);
        // Circle cap above the bar top edge, and background beside the cap.
        samples['protrusion'] = pixelAt(centreX, topY - 4);
        samples['beside cap'] = pixelAt(centreX - 32, topY - 4);
        // One row above the bar top edge, clear of the disc: the cap must
        // stand this far proud of the bar, not sit flush under it.
        samples['beside cap at bar top'] = pixelAt(centreX - 42, topY - 1);
      });

      expect(isGreen(samples['disc west']!), isTrue);
      expect(isGreen(samples['disc bottom']!), isTrue);
      expect(isGreen(samples['disc down-right']!), isTrue);
      expect(isGreen(samples['protrusion']!), isTrue);
      expect(isWhite(samples['beside cap']!), isFalse);
      expect(isGreen(samples['beside cap']!), isFalse);
      expect(
        isWhite(samples['beside cap at bar top']!),
        isFalse,
        reason: 'beside cap at bar top should be background, not bar body',
      );
      expect(isGreen(samples['beside cap at bar top']!), isFalse);

      for (final name in <String>[
        'gap west',
        'gap east',
        'gap down-left',
        'gap down-right',
        'gap bottom',
      ]) {
        final px = samples[name]!;
        expect(isGreen(px), isFalse, reason: '$name should miss the disc');
        expect(
          isWhite(px),
          isFalse,
          reason: '$name should be empty gap, not bar body',
        );
      }
    });
  });

  // At the edge destinations the notch shoulder must turn down inside
  // the bar, clear of the corner arc, with the gap ring intact.
  group('edge notch', () {
    testWidgets('notch shoulders stay inside the bar at both edges', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(375, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      bool isGreen(List<int> px) =>
          (px[0] - 45).abs() < 30 &&
          (px[1] - 124).abs() < 30 &&
          (px[2] - 119).abs() < 30;
      bool isWhite(List<int> px) => px[0] > 250 && px[1] > 250 && px[2] > 248;

      for (final destination in <AppBottomNavDestination>[
        AppBottomNavDestination.account,
        AppBottomNavDestination.home,
      ]) {
        await tester.pumpWidget(
          testHarness(
            RepaintBoundary(
              key: const Key('nav-capture'),
              child: AppBottomNavigationBar(
                selectedDestination: destination,
                onDestinationSelected: _ignoreDestination,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final centreX = _expectedCentreX(destination, 375);
        final samples = <String, List<int>>{};
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const Key('nav-capture')),
          );
          final image = await boundary.toImage(pixelRatio: 1);
          final data = await image.toByteData();
          final bytes = data!.buffer.asUint8List();

          List<int> pixelAt(double x, double y) {
            final index = (y.round() * image.width + x.round()) * 4;
            return bytes.sublist(index, index + 4);
          }

          // Well under each shoulder curve the body is solid on both
          // sides of the circle, clear of the antialiased stroke.
          samples['west shoulder'] = pixelAt(centreX - 28, 18);
          samples['east shoulder'] = pixelAt(centreX + 28, 18);
          // Inside the corner arc zone the top edge must already have
          // turned down: no bar body reaches the corner square.
          samples['outer corner'] = pixelAt(
            destination == AppBottomNavDestination.home ? 364 : 11,
            11,
          );
          samples['gap west'] = pixelAt(centreX - 22.5, 20);
          samples['gap east'] = pixelAt(centreX + 22.5, 20);
          samples['gap bottom'] = pixelAt(centreX, 42.5);
          samples['disc west'] = pixelAt(centreX - 18, 20);
          samples['disc east'] = pixelAt(centreX + 18, 20);
        });

        expect(
          isWhite(samples['west shoulder']!),
          isTrue,
          reason: 'west shoulder for $destination should meet the bar body',
        );
        expect(
          isWhite(samples['east shoulder']!),
          isTrue,
          reason: 'east shoulder for $destination should meet the bar body',
        );
        expect(
          isWhite(samples['outer corner']!),
          isFalse,
          reason: 'outer corner for $destination should stay empty',
        );
        expect(isGreen(samples['disc west']!), isTrue);
        expect(isGreen(samples['disc east']!), isTrue);
        for (final name in <String>['gap west', 'gap east', 'gap bottom']) {
          final px = samples[name]!;
          expect(isGreen(px), isFalse, reason: '$name for $destination');
          expect(
            isWhite(px),
            isFalse,
            reason: '$name for $destination should be empty gap',
          );
        }
      }
    });
  });
}

void _ignoreDestination(AppBottomNavDestination destination) {}
