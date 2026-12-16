import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';

/// A single notification row in the inbox.
///
/// Unread rows sit on a faint brand wash with a trailing dot and a stronger
/// timestamp; read rows stay neutral on white. The leading glyph is a tinted
/// circle so the type is recognisable before the title is read.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    required this.title,
    required this.body,
    required this.relativeTime,
    required this.icon,
    required this.iconBackground,
    required this.iconForeground,
    required this.isUnread,
    required this.unreadSemanticLabel,
    this.onTap,
    super.key,
  });

  final String title;
  final String body;
  final String relativeTime;
  final AppIconData icon;
  final Color iconBackground;
  final Color iconForeground;
  final bool isUnread;
  final String unreadSemanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: isUnread ? AppColors.surfaceAccent : AppColors.surfaceWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(
          color: isUnread ? AppColors.primary200 : colors.borderDefault,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: AppDimensions.iconButtonSize,
                height: AppDimensions.iconButtonSize,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: AppIcon(
                  icon,
                  size: AppDimensions.iconSm,
                  color: iconForeground,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                (isUnread
                                        ? AppTypography.labelSemiBold
                                        : AppTypography.labelRegular)
                                    .copyWith(
                                      color: isUnread
                                          ? colors.textPrimary
                                          : colors.textSecondary,
                                    ),
                          ),
                        ),
                        if (isUnread) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: NotificationUnreadDot(
                              semanticLabel: unreadSemanticLabel,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.captionRegular.copyWith(
                        color: isUnread
                            ? colors.textSecondary
                            : colors.textGrey,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      relativeTime,
                      style:
                          (isUnread
                                  ? AppTypography.captionSmallSemiBold
                                  : AppTypography.captionSmall)
                              .copyWith(
                                color: isUnread
                                    ? colors.textAccent
                                    : colors.textLightGrey,
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The unread marker beside a notification title.
class NotificationUnreadDot extends StatelessWidget {
  const NotificationUnreadDot({this.semanticLabel, super.key});

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: AppColors.actionSecondary,
        shape: BoxShape.circle,
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: dot);
    }
    return Semantics(label: semanticLabel, child: dot);
  }
}
