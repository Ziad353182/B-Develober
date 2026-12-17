import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import '../layout/app_responsive.dart';
import 'app_icon_button.dart';

/// The frame every page is built in.
///
/// It owns the four things a page must not decide for itself: the background
/// colour, the header, the horizontal margin (16 on a phone, 32 from the tablet
/// breakpoint up) and the cap on the content's width. A page that builds its own
/// `Scaffold` will drift from the design on the first tablet it is opened on.
///
/// The content is centred and capped at [AppDimensions.tabletContentMaxWidth]
/// on anything larger than a phone, because a line of Arabic running the full
/// width of a tablet is hard to track back to the start of the next one.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    this.title,
    this.leading,
    this.actions = const <Widget>[],
    this.bottomBar,
    this.bottomBarFullBleed = false,
    this.showBackButton = true,
    this.backIcon = AppIcons.backArrow,
    this.onBack,
    this.backgroundColor,
    this.applyHorizontalPadding = true,
    this.capContentWidth = true,
    this.resizeToAvoidBottomInset = true,
    super.key,
  });

  final Widget body;

  /// Shown in the header. With no title and no actions the header is omitted
  /// entirely, which is what a full-bleed screen wants.
  final String? title;

  /// Replaces the back button.
  final Widget? leading;

  final List<Widget> actions;

  /// Pinned above the bottom safe area: the primary action of a form, or a
  /// total. Gets its own padding and the design's hairline above it.
  final Widget? bottomBar;

  /// Places [bottomBar] edge to edge, with no surface, hairline or padding
  /// of its own: the bar paints its own, as the bottom navigation bar does.
  /// The form chrome above would draw a second straight edge through its
  /// notch. The bar is then responsible for the bottom inset itself.
  final bool bottomBarFullBleed;

  final bool showBackButton;

  /// Glyph of the default back button. The shared header uses the stem arrow;
  /// a screen whose design draws a chevron overrides it.
  final AppIconData backIcon;

  /// Overrides what the back button does — for a form that must confirm before
  /// discarding what the pharmacist typed.
  final VoidCallback? onBack;

  final Color? backgroundColor;

  /// Set false for a page whose content must reach the screen edges: a map, a
  /// full-width carousel, a list whose rows have their own padding.
  final bool applyHorizontalPadding;

  final bool capContentWidth;

  /// Set false where the content must not be resized by the keyboard — a page
  /// with a fixed background image.
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final screenSize = context.screenSize;
    final hasHeader =
        title != null || actions.isNotEmpty || _showsLeading(context);

    Widget content = body;

    if (applyHorizontalPadding) {
      content = Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppResponsive.horizontalPadding(screenSize),
        ),
        child: content,
      );
    }

    if (capContentWidth && !screenSize.isPhone) {
      content = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppResponsive.contentMaxWidth(screenSize),
          ),
          child: content,
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor ?? colors.surfaceApp,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: hasHeader ? _header(context) : null,
      body: SafeArea(
        // The header already sits below the status bar, and the bottom bar
        // handles its own inset.
        top: !hasHeader,
        bottom: bottomBar == null,
        child: content,
      ),
      bottomNavigationBar: bottomBar == null
          ? null
          : _BottomBar(
              fullBleed: bottomBarFullBleed,
              // Read here, above the Scaffold: the Scaffold strips the
              // bottom view inset for everything below it, so the bar
              // could never see the keyboard from inside.
              bottomInset: context.keyboardInset,
              child: bottomBar!,
            ),
    );
  }

  // A page that supplies its own back shows the button even with nothing
  // under it to pop to: a cold deep link is a root with no stack.
  bool _showsLeading(BuildContext context) =>
      leading != null ||
      (showBackButton && (onBack != null || Navigator.of(context).canPop()));

  PreferredSizeWidget _header(BuildContext context) {
    final showsLeading = _showsLeading(context);
    // The leading slot is the page padding plus the padded tap target, so
    // the back tile sits inset like every other edge of the page instead of
    // flush against the screen. The trailing slot mirrors it when the page
    // has no actions: a centered title is centered between its slots, so
    // without the mirror the title sits half a leading slot off screen
    // center and long names run under the back button.
    const leadingWidth = AppSpacing.md + AppDimensions.minTapTarget;
    final colors = context.appColors;

    return AppBar(
      // Tall enough for the 48 tap target the back button pads out to; the
      // theme's 44 is the painted tile alone and clipped its own target.
      toolbarHeight: AppDimensions.minTapTarget,
      title: title == null
          ? null
          : Text(
              title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: showsLeading ? leadingWidth : null,
      leading: !showsLeading
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
              child:
                  leading ??
                  AppIconButton(
                    // The glyph is marked directional, so it flips in Arabic.
                    // The drawn back control is a bordered circle on white.
                    icon: backIcon,
                    tileSize: AppDimensions.headerBackTileSize,
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: onBack ?? Navigator.of(context).pop,
                    showBorder: true,
                    circular: true,
                    backgroundColor: colors.surfaceWhite,
                  ),
            ),
      actions: <Widget>[
        ...actions,
        if (actions.isEmpty && showsLeading)
          const SizedBox(width: leadingWidth),
      ],
    );
  }
}

/// The pinned bar at the foot of a page.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.child,
    required this.fullBleed,
    required this.bottomInset,
  });

  final Widget child;
  final bool fullBleed;

  /// The keyboard height, captured by [AppScaffold] above the Scaffold.
  /// Without it the pinned bar stays at the screen bottom and the
  /// keyboard, a separate window on Android, covers the primary action.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    if (fullBleed) {
      return child;
    }
    final colors = context.appColors;
    final screenSize = context.screenSize;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceWhite,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppResponsive.horizontalPadding(screenSize),
            AppSpacing.sm,
            AppResponsive.horizontalPadding(screenSize),
            AppSpacing.sm + bottomInset,
          ),
          child: child,
        ),
      ),
    );
  }
}
