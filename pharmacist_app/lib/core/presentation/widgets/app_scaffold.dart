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
    this.showBackButton = true,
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

  final bool showBackButton;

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
          : _BottomBar(child: bottomBar!),
    );
  }

  bool _showsLeading(BuildContext context) =>
      leading != null || (showBackButton && Navigator.of(context).canPop());

  PreferredSizeWidget _header(BuildContext context) => AppBar(
    title: title == null ? null : Text(title!),
    automaticallyImplyLeading: false,
    leading:
        leading ??
        (showBackButton && Navigator.of(context).canPop()
            ? AppIconButton(
                // The glyph is marked directional, so it flips in Arabic.
                icon: AppIcons.back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack ?? Navigator.of(context).pop,
              )
            : null),
    actions: actions,
  );
}

/// The pinned bar at the foot of a page.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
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
            AppSpacing.sm,
          ),
          child: child,
        ),
      ),
    );
  }
}
