import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/app_status_colors.dart';
import '../../theme/tokens/tokens.dart';
import 'media/app_icon.dart';

/// The status families a pill or a banner can take.
///
/// Named after what they mean, not after their colour: a reviewer reading
/// `AppStatus.prescription` knows why that row is purple.
enum AppStatus {
  success,
  warning,
  error,
  info,

  /// Anything to do with a prescription. Deliberately outside the
  /// success/warning/error ramp — a prescription being attached is neither good
  /// news nor bad, and colouring it as one would mislead.
  prescription,

  /// No status. Renders in the neutral grey, for a draft or an archived row.
  neutral,
}

/// Resolves an [AppStatus] against the theme.
extension AppStatusPalette on AppStatus {
  StatusPalette resolve(BuildContext context) {
    final colors = context.appColors;
    return switch (this) {
      AppStatus.success => colors.success,
      AppStatus.warning => colors.warning,
      AppStatus.error => colors.error,
      AppStatus.info => colors.info,
      AppStatus.prescription => colors.prescription,
      AppStatus.neutral => StatusPalette(
        base: colors.textGrey,
        background: colors.surfaceGrey,
        border: colors.borderDefault,
        foreground: colors.textSecondary,
      ),
    };
  }
}

/// A pill carrying a state: "awaiting approval", "delivered", "rejected".
///
/// Colour alone never carries the meaning — the pill always has its label, so
/// the status survives a colour-blind reader and a black and white printout of
/// a screenshot. The optional dot and icon are reinforcement, not substitutes.
class AppStatusPill extends StatelessWidget {
  const AppStatusPill({
    required this.label,
    required this.status,
    this.icon,
    this.showDot = false,
    super.key,
  }) : _isChip = false;

  /// The smaller variant the design calls a chip: a filter or a tag rather than
  /// a state. Same colours, 26 pt tall and lighter type.
  const AppStatusPill.chip({
    required this.label,
    this.status = AppStatus.neutral,
    this.icon,
    super.key,
  }) : showDot = false,
       _isChip = true;

  final String label;
  final AppStatus status;
  final AppIconData? icon;

  /// A filled dot before the label, as the design shows on a live order.
  final bool showDot;

  final bool _isChip;

  @override
  Widget build(BuildContext context) {
    final palette = status.resolve(context);
    final height = _isChip
        ? AppDimensions.chipHeight
        : AppDimensions.statusPillHeight;
    final textStyle = _isChip
        ? AppTypography.captionRegular
        : AppTypography.captionMedium;

    return Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: AppRadius.pill,
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (showDot) ...<Widget>[
            Container(
              height: AppSpacing.xxs + 2,
              width: AppSpacing.xxs + 2,
              decoration: BoxDecoration(
                color: palette.base,
                borderRadius: AppRadius.pill,
              ),
            ),
            const SizedBox(width: AppSpacing.xxs),
          ],
          if (icon != null) ...<Widget>[
            AppIcon(icon!, size: AppDimensions.iconXs, color: palette.base),
            const SizedBox(width: AppSpacing.xxs),
          ],
          Flexible(
            child: Text(
              label,
              style: textStyle.copyWith(color: palette.foreground),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small count or marker attached to something else.
///
/// Distinct from [AppStatusPill]: a pill names a state in words, a badge
/// carries a number. Use a pill wherever the meaning matters.
class AppBadge extends StatelessWidget {
  const AppBadge({
    required this.label,
    this.status = AppStatus.error,
    this.semanticLabel,
    super.key,
  });

  /// A count, rendered as `99+` above ninety-nine by the caller.
  const AppBadge.count({
    required int count,
    this.status = AppStatus.error,
    this.semanticLabel,
    super.key,
  }) : label = count > 99 ? '99+' : '$count';

  final String label;
  final AppStatus status;

  /// What a screen reader says. A bare "3" means nothing; pass "3 new orders".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = status.resolve(context);

    return Semantics(
      label: semanticLabel,
      child: Container(
        constraints: const BoxConstraints(minWidth: AppSpacing.md),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxs,
          vertical: 1,
        ),
        decoration: BoxDecoration(
          color: palette.base,
          borderRadius: AppRadius.pill,
        ),
        child: Text(
          label,
          // A count reads the same way in both languages.
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          style: AppTypography.captionXxSmallMedium.copyWith(
            color: context.appColors.textOnDark,
          ),
        ),
      ),
    );
  }
}
