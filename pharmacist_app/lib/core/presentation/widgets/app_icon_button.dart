import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'media/app_icon.dart';

/// A tappable icon, with an optional count badge.
///
/// [tooltip] is **required**, not optional. An icon alone tells a screen reader
/// nothing, and on a bilingual app an unlabelled glyph is guesswork for a
/// sighted user too. Making it required means no header ships with a mystery
/// button; the tooltip is the accessibility label as well, so one value does
/// both jobs.
///
/// The painted tile is the design's 44, but the tap target is padded out to
/// [AppDimensions.minTapTarget]: the design draws the box and the platform
/// guidelines decide what a finger has to hit.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badgeCount,
    this.iconColor,
    this.backgroundColor,
    this.iconSize = AppDimensions.iconMd,
    this.tileSize = AppDimensions.iconButtonSize,
    this.showBorder = false,
    this.circular = false,
    this.canRequestFocus = true,
    super.key,
  });

  final AppIconData icon;

  /// Shown on a long press and read aloud by a screen reader. Required.
  final String tooltip;

  final VoidCallback? onPressed;

  /// Number shown in the corner badge. `null` or a non-positive count hides
  /// it; anything above 99 renders as `99+`, because the count stops being
  /// useful before the badge stops fitting.
  final int? badgeCount;

  final Color? iconColor;
  final Color? backgroundColor;
  final double iconSize;

  /// Painted tile edge. Defaults to the design's 44; the header back ring
  /// passes its own size. The tap target stays at the platform minimum.
  final double tileSize;

  /// Draws the design's hairline around the tile, for a button that sits on a
  /// white surface and needs an edge to read as a control.
  final bool showBorder;

  /// Rounds the tile into the circle the header back button is drawn as,
  /// instead of the small radius every other icon button keeps.
  final bool circular;
  /// Whether tapping this button moves keyboard focus to it.
  ///
  /// Pass false for a button that lives **inside** a focused control — the
  /// reveal toggle in a password field is the case that matters. Taking focus
  /// there closes the keyboard and ends the edit, so the pharmacist reveals
  /// the password and then has to tap back into the field to carry on typing.
  final bool canRequestFocus;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEnabled = onPressed != null;
    final resolvedIconColor = isEnabled
        ? (iconColor ?? colors.iconBlack)
        : colors.iconLightGrey;

    final glyph = AppIcon(icon, size: iconSize, color: resolvedIconColor);

    final tile = Container(
      height: tileSize,
      width: tileSize,
      height: AppDimensions.iconButtonSize,
      width: AppDimensions.iconButtonSize,
      // Without an alignment a sized `Container` hands its child **tight**
      // constraints, and a tight 44x44 overrides the glyph's own width and
      // height: every icon button in the app drew its glyph at 44 whatever
      // `iconSize` asked for. Aligning the child makes the constraints loose,
      // so the glyph is the size it was told to be.
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.transparent,
        borderRadius: circular ? AppRadius.allFull : AppRadius.allSm,
        border: showBorder ? AppBorders.all : null,
      ),
      // The tile's tight size would stretch a bordered-circle glyph to
      // fill it; the header back caret is drawn at iconSize instead.
      child: circular
          ? Center(
              child: SizedBox.square(dimension: iconSize, child: glyph),
            )
          : glyph,
    );

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: isEnabled,
        label: tooltip,
        child: ExcludeSemantics(
          child: InkResponse(
            onTap: onPressed,
            canRequestFocus: canRequestFocus,
            radius: AppDimensions.minTapTarget / 2,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.minTapTarget,
                minWidth: AppDimensions.minTapTarget,
              ),
              child: Center(
                child: badgeCount == null || badgeCount! <= 0
                // Sized to the tile, not to whatever room is going. An
                // unconstrained `Center` takes the largest size its parent
                // allows, which inside a text field's suffix slot is the
                // whole field: the glyph then floats in the middle of the box
                // instead of sitting at its trailing edge.
                widthFactor: 1,
                heightFactor: 1,
                child: badgeCount == null || badgeCount == 0
                    ? tile
                    : Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          tile,
                          PositionedDirectional(
                            top: 0,
                            end: 0,
                            child: _CountBadge(count: badgeCount!),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The small count in the corner of an icon button.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: AppSpacing.md),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
    decoration: BoxDecoration(
      color: context.appColors.error.base,
      borderRadius: AppRadius.pill,
    ),
    child: Text(
      count > 99 ? '99+' : '$count',
      // Forced left to right: a number is read the same way in both languages,
      // and `99+` in an RTL paragraph would otherwise render as `+99`.
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      style: AppTypography.captionXxSmallMedium.copyWith(
        color: context.appColors.textOnDark,
      ),
    ),
  );
}
