import 'package:material_ui/material_ui.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/app_formatters.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/patient_request.dart';
import '../../domain/patient_request_rules.dart';

/// The four progression steps with their stamps: done steps carry a check,
/// the step still ahead carries a clock.
class ChosenOrderTimeline extends StatelessWidget {
  const ChosenOrderTimeline({required this.order, super.key});

  final ChosenOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final formatters = AppFormatters(Localizations.localeOf(context));
    const steps = OrderProgressionRule.progression;

    final children = <Widget>[];
    for (var i = 0; i < steps.length; i++) {
      final entry = _entryFor(steps[i]);
      final isDone = entry != null;
      children.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Column(
              children: <Widget>[
                Container(
                  width: AppDimensions.iconButtonSize,
                  height: AppDimensions.iconButtonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? colors.surfaceAccent : colors.surfaceGrey,
                    border: Border.all(
                      color: isDone ? colors.borderBrand : colors.borderDefault,
                    ),
                  ),
                  child: Center(
                    child: AppIcon(
                      isDone ? AppIcons.sealCheck : AppIcons.clock,
                      size: AppDimensions.iconXs,
                      color: isDone ? colors.iconAccent : colors.textLightGrey,
                    ),
                  ),
                ),
                if (i < steps.length - 1)
                  Container(
                    width: 2,
                    height: AppSpacing.md,
                    color: isDone ? colors.borderBrand : colors.borderDefault,
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    switch (steps[i]) {
                      RequestStatus.chosen => l10n.orderStatusChosen,
                      RequestStatus.preparing => l10n.orderStatusPreparing,
                      RequestStatus.readyForPickup => l10n.orderStatusReady,
                      _ => l10n.orderStatusDelivered,
                    },
                    style: AppTypography.subtitle.copyWith(
                      color: isDone ? colors.textPrimary : colors.textGrey,
                    ),
                  ),
                  if (entry != null)
                    Text(
                      l10n.orderTodayAt(formatters.time(entry.at)),
                      style: AppTypography.captionRegular.copyWith(
                        color: colors.textGrey,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(children: children);
  }

  OrderTimelineEntry? _entryFor(RequestStatus status) {
    for (final entry in order.timeline) {
      if (entry.status == status) {
        return entry;
      }
    }
    return null;
  }
}
