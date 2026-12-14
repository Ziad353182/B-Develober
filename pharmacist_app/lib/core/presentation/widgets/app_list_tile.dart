import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'media/app_icon.dart';

/// A row in a list: leading glyph, title, optional subtitle, trailing content.
///
/// The chevron is [AppIcons.chevronEnd], which is marked directional, so
/// [AppIcon] points it left in Arabic without the widget doing anything — and
/// it must not be mirrored again here.
class AppListTile extends StatelessWidget {
  const AppListTile({
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.leadingIconColor,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    super.key,
  }) : assert(
         leadingIcon == null || leading == null,
         'Pass a leading icon or a leading widget, not both.',
       );

  final String title;
  final String? subtitle;

  /// Shorthand for the common case: a single glyph.
  final AppIconData? leadingIcon;

  /// Anything else at the leading edge — an avatar, a thumbnail.
  final Widget? leading;

  /// A value, a pill, a switch. Not a chevron: use [showChevron] for that, so
  /// every navigating row gets the same one.
  final Widget? trailing;

  final VoidCallback? onTap;

  /// Adds the design's trailing chevron, for a row that opens a screen.
  final bool showChevron;

  final Color? leadingIconColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          children: <Widget>[
            if (leadingIcon != null) ...<Widget>[
              AppIcon(
                leadingIcon!,
                size: AppDimensions.iconMd,
                color: leadingIconColor ?? colors.textGrey,
              ),
              const SizedBox(width: AppSpacing.sm),
            ] else if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTypography.subtitle.copyWith(
                      color: colors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle!,
                      style: AppTypography.captionRegular.copyWith(
                        color: colors.textGrey,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              trailing!,
            ],
            if (showChevron) ...<Widget>[
              const SizedBox(width: AppSpacing.xxs),
              AppIcon(
                AppIcons.chevronEnd,
                size: AppDimensions.iconXs,
                color: colors.textLightGrey,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
