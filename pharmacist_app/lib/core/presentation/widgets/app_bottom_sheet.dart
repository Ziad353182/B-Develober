import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'app_icon_button.dart';

/// The app's modal bottom sheet.
///
/// Two things it gets right that a bare `showModalBottomSheet` does not.
///
/// It adds the keyboard inset to its own padding, so a sheet containing a text
/// field is not covered by the keyboard it opened — the single most common bug
/// in a hand-written sheet.
///
/// And it caps its height at 90 per cent of the screen, leaving the page
/// visible behind it. A sheet at full height reads as a page, and the user
/// loses the one cue that tells them a swipe down will close it.
abstract final class AppBottomSheet {
  /// Fraction of the screen a sheet may grow to.
  static const double maxHeightFactor = 0.9;

  /// Shows [builder] in a sheet and returns whatever it pops.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    String? title,
    bool isDismissible = true,
    bool showCloseButton = true,
    EdgeInsetsGeometry padding = const EdgeInsets.all(AppSpacing.md),
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    // The back gesture must respect a sheet that cannot be dismissed.
    enableDrag: isDismissible,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
    ),
    builder: (sheetContext) => _SheetFrame(
      title: title,
      padding: padding,
      showCloseButton: showCloseButton && isDismissible,
      child: builder(sheetContext),
    ),
  );
}

/// The frame: optional header, then the content, with the keyboard accounted
/// for.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.child,
    required this.padding,
    required this.showCloseButton,
    this.title,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool showCloseButton;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SafeArea(
      // The sheet's own background reaches the bottom edge; only the content
      // needs insetting.
      bottom: false,
      child: Padding(
        // The keyboard inset, added to the content padding rather than
        // replacing it: a field at the bottom of the sheet stays visible and
        // keeps its margin.
        padding: EdgeInsets.only(bottom: context.keyboardInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.xs,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title!,
                        style: AppTypography.subtitleLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (showCloseButton)
                      AppIconButton(
                        icon: AppIcons.close,
                        tooltip: context.l10n.actionClose,
                        iconSize: AppDimensions.iconSm,
                        onPressed: Navigator.of(context).pop,
                      ),
                  ],
                ),
              ),
            Flexible(
              child: SingleChildScrollView(
                padding: padding,
                child: SafeArea(top: false, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
