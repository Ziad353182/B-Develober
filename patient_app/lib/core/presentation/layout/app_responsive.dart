import 'package:material_ui/material_ui.dart';

import '../../theme/tokens/tokens.dart';

/// The size classes the layouts are written against.
enum ScreenSize {
  /// A handset, in either orientation.
  phone,

  /// A small tablet, or a large one in portrait.
  tablet,

  /// A large tablet in landscape, and desktop sizes in a debug build.
  wide;

  bool get isPhone => this == ScreenSize.phone;

  /// True for [tablet] and [wide]: the question most layouts actually ask.
  bool get isAtLeastTablet => this != ScreenSize.phone;

  bool get isWide => this == ScreenSize.wide;
}

/// Resolves a window size to a [ScreenSize].
abstract final class AppResponsive {
  /// Classifies by the **shortest side**, not the width.
  ///
  /// A phone held sideways is 800 points wide and still a phone: it has a
  /// tablet's width and none of its room, and a two column layout on it leaves
  /// each column too short to show a row. The shortest side is what stays
  /// constant when the device rotates, so it is what the breakpoints compare.
  static ScreenSize of(Size size) {
    final shortestSide = size.shortestSide;
    if (shortestSide >= AppDimensions.wideBreakpoint) {
      return ScreenSize.wide;
    }
    if (shortestSide >= AppDimensions.tabletBreakpoint) {
      return ScreenSize.tablet;
    }
    return ScreenSize.phone;
  }

  /// The page's horizontal margin for [screenSize].
  static double horizontalPadding(ScreenSize screenSize) => screenSize.isPhone
      ? AppSpacing.screenHorizontalPhone
      : AppSpacing.screenHorizontalTablet;

  /// How wide the content column is allowed to grow.
  ///
  /// Unbounded on a phone, capped on anything larger: a line of Arabic running
  /// the full width of a tablet is hard to track back to the start of the next
  /// one.
  static double contentMaxWidth(ScreenSize screenSize) => screenSize.isPhone
      ? double.infinity
      : AppDimensions.tabletContentMaxWidth;

  /// Columns for a grid of cards at [screenSize].
  static int gridColumns(ScreenSize screenSize) => switch (screenSize) {
    ScreenSize.phone => 1,
    ScreenSize.tablet => 2,
    ScreenSize.wide => 3,
  };
}

/// Reads the current [ScreenSize] from a [BuildContext].
extension ResponsiveContext on BuildContext {
  /// The size class of the window.
  ///
  /// Uses `MediaQuery.sizeOf`, so a widget reading this rebuilds when the
  /// window changes size and not when anything else in the media query does.
  ScreenSize get screenSize => AppResponsive.of(MediaQuery.sizeOf(this));

  bool get isPhone => screenSize.isPhone;

  bool get isAtLeastTablet => screenSize.isAtLeastTablet;

  double get screenHorizontalPadding =>
      AppResponsive.horizontalPadding(screenSize);

  double get contentMaxWidth => AppResponsive.contentMaxWidth(screenSize);

  /// Picks one of three values for the current size class.
  ///
  /// `tablet` falls back to `phone` and `wide` to `tablet`, so a layout only
  /// has to name the sizes where it actually differs.
  T responsive<T>({required T phone, T? tablet, T? wide}) =>
      switch (screenSize) {
        ScreenSize.phone => phone,
        ScreenSize.tablet => tablet ?? phone,
        ScreenSize.wide => wide ?? tablet ?? phone,
      };
}

/// Builds a different subtree per size class.
///
/// Use it when the arrangement differs — a list beside a detail pane instead of
/// a list that pushes one. For a value that merely changes (a padding, a column
/// count) use `context.responsive` instead: a whole second subtree for a number
/// loses the state of everything in it when the device rotates.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    required this.phone,
    this.tablet,
    this.wide,
    super.key,
  });

  final WidgetBuilder phone;

  /// Falls back to [phone] when absent.
  final WidgetBuilder? tablet;

  /// Falls back to [tablet], then [phone].
  final WidgetBuilder? wide;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // The layout constraints, not the window: inside a split view the pane is
    // narrower than the screen, and it is the pane the layout has to fit.
    builder: (context, constraints) {
      final screenSize = AppResponsive.of(constraints.biggest);
      final builder = switch (screenSize) {
        ScreenSize.phone => phone,
        ScreenSize.tablet => tablet ?? phone,
        ScreenSize.wide => wide ?? tablet ?? phone,
      };
      return builder(context);
    },
  );
}
