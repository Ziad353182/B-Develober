import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'app_icon_button.dart';
import 'app_status_pill.dart';
import 'media/app_animated_status_icon.dart';

/// An inline notice above or inside a screen's content.
///
/// For something the pharmacist must know while they work: a licence awaiting
/// approval, an objection window closing, a price that changed since the order
/// was placed. Unlike a snack bar it does not disappear, which is the point —
/// a condition that persists should be visible for as long as it lasts.
///
/// It is announced as a live region so a screen reader reads it when it
/// appears, rather than only when the user happens to reach it.
class AppStatusBanner extends StatelessWidget {
  const AppStatusBanner({
    required this.message,
    required this.status,
    this.title,
    this.icon,
    this.onDismiss,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  }) : assert(
         actionLabel == null || onActionPressed != null,
         'A banner action needs a callback.',
       );

  final String message;
  final AppStatus status;
  final String? title;

  /// Overrides the glyph the status would pick.
  final AppIconData? icon;

  /// Shows a close button. Omit for a condition the user cannot dismiss.
  final VoidCallback? onDismiss;

  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final palette = status.resolve(context);
    final l10n = context.l10n;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: AppRadius.card,
          border: Border.all(color: palette.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Animated rather than drawn flat: a banner that appears at the
            // head of a form the pharmacist is already reading is easy to
            // miss, and the glyph's own motion is what catches the eye. It
            // animates when it arrives and when its status changes, never on
            // an unrelated rebuild — see `AppAnimatedStatusIcon`.
            AppAnimatedStatusIcon(status: status, icon: icon),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (title != null) ...<Widget>[
                    Text(
                      title!,
                      style: AppTypography.captionSemiBold.copyWith(
                        color: palette.foreground,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                  ],
                  Text(
                    message,
                    style: AppTypography.captionRegular.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                  if (actionLabel != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxs),
                    Semantics(
                      container: true,
                      button: true,
                      label: actionLabel,
                      onTap: onActionPressed,
                      child: ExcludeSemantics(
                        child: InkWell(
                          onTap: onActionPressed,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: AppDimensions.minTapTarget,
                              minHeight: AppDimensions.minTapTarget,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: 1,
                              heightFactor: 1,
                              child: Text(
                                actionLabel!,
                                style: AppTypography.captionSemiBold.copyWith(
                                  color: palette.base,
                                  decoration: TextDecoration.underline,
                                  decorationColor: palette.base,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onDismiss != null)
              AppIconButton(
                icon: AppIcons.close,
                tooltip: l10n.actionClose,
                onPressed: onDismiss,
                iconSize: AppDimensions.iconXs,
                iconColor: palette.foreground,
                tileSize: AppDimensions.iconXs,
              ),
          ],
        ),
      ),
    );
  }
}
