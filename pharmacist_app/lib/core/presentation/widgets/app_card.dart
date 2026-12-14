import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';

/// The card the whole app is built from.
///
/// It paints the design's own shadow rather than using Material's `elevation`.
/// Material 3 renders elevation partly as a surface tint, which would shift the
/// card's white towards the brand colour — the design wants white with a faint
/// shadow, and those are not the same thing.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.backgroundColor,
    this.borderColor,
    this.showShadow = true,
    this.semanticLabel,
    super.key,
  });

  final Widget child;

  /// Makes the whole card tappable. A card that opens a detail screen should
  /// use this rather than a chevron button, so the target is the card.
  final VoidCallback? onTap;

  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  /// Overrides the hairline — pass a status colour to mark a card that needs
  /// attention.
  final Color? borderColor;

  final bool showShadow;

  /// What a screen reader announces for the card as a whole. Worth setting on
  /// a card whose contents are a grid of short labels.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceWhite,
        borderRadius: AppRadius.card,
        border: Border.all(color: borderColor ?? colors.borderDefault),
        boxShadow: showShadow ? AppShadows.card : AppShadows.none,
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.card,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    return semanticLabel == null
        ? content
        : Semantics(label: semanticLabel, container: true, child: content);
  }
}

/// A heading above a section of a page, with an optional action on the end.
///
/// The action is a text button, never an icon: "see all" has to be readable in
/// both languages, and an arrow next to a heading reads as decoration.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  }) : assert(
         actionLabel == null || onActionPressed != null,
         'A section action needs a callback: a label with nothing behind it '
         'looks tappable and is not.',
       );

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: AppTypography.sectionHeading.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: AppTypography.captionRegular.copyWith(
                    color: colors.textGrey,
                  ),
                ),
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onActionPressed,
            child: Text(
              actionLabel!,
              style: AppTypography.buttonMedium.copyWith(
                color: colors.borderBrand,
              ),
            ),
          ),
      ],
    );
  }
}

/// A one pixel rule.
///
/// Wraps `Divider` only to give it the design's inset behaviour: a divider
/// between list rows is inset from the leading edge so it does not cut across
/// the row's icon, and [AppDivider.full] is the one that spans everything.
class AppDivider extends StatelessWidget {
  const AppDivider({this.indent = AppSpacing.md, super.key});

  /// A rule across the full width, for the foot of a header or a sheet.
  const AppDivider.full({super.key}) : indent = 0;

  /// Inset from the **leading** edge, which flips with the text direction.
  final double indent;

  @override
  Widget build(BuildContext context) => Divider(
    height: AppDimensions.dividerThickness,
    thickness: AppDimensions.dividerThickness,
    color: context.appColors.borderDefault,
    indent: indent,
  );
}
