import 'package:material_ui/material_ui.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/app_formatters.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/patient_request.dart';

/// One chat bubble with its sender avatar and time.
class ChosenOrderChatBubble extends StatelessWidget {
  const ChosenOrderChatBubble({required this.message, super.key});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final formatters = AppFormatters(Localizations.localeOf(context));
    final isPharmacist = message.sender == ChatSender.pharmacist;

    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 290),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isPharmacist ? colors.actionPrimary : colors.surfaceWhite,
        borderRadius: AppRadius.card,
        border: isPharmacist ? null : Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            message.body,
            style: AppTypography.bodyRegular.copyWith(
              color: isPharmacist ? colors.textOnDark : colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              formatters.time(message.sentAt),
              style: AppTypography.captionSmall.copyWith(
                color: isPharmacist
                    ? colors.textOnDark.withValues(alpha: 0.75)
                    : colors.textGrey,
              ),
            ),
          ),
        ],
      ),
    );

    final avatar = Container(
      width: AppDimensions.buttonHeightMedium,
      height: AppDimensions.buttonHeightMedium,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isPharmacist ? colors.surfaceAccent : colors.surfaceWhite,
        border: isPharmacist ? null : Border.all(color: colors.borderDefault),
      ),
      child: Center(
        child: AppIcon(
          isPharmacist ? AppIcons.asclepius : AppIcons.profile,
          size: AppDimensions.iconSm,
          color: isPharmacist ? colors.iconAccent : colors.textGrey,
        ),
      ),
    );

    return Align(
      alignment: isPharmacist
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!isPharmacist) ...<Widget>[
            avatar,
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(child: bubble),
          if (isPharmacist) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            avatar,
          ],
        ],
      ),
    );
  }
}
