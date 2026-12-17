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

  // The design draws a 32 step circle with a 30 connector under every row,
  // trailing spacer included; no dimension token covers either.
  static const double _stepSize = 32;
  static const double _connectorHeight = 30;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final formatters = AppFormatters(Localizations.localeOf(context));
    final now = DateTime.now();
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
                  width: _stepSize,
                  height: _stepSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone
                        ? AppColors.actionPrimaryTint
                        : colors.surfaceGrey,
                    border: isDone
                        ? Border.all(
                            color: colors.borderBrand,
                            width: AppDimensions.emphasisBorderWidth,
                          )
                        : null,
                  ),
                  child: Center(
                    child: AppIcon(
                      isDone ? AppIcons.sealCheck : AppIcons.clock,
                      size: AppDimensions.iconXs,
                      color: isDone ? colors.iconAccent : colors.iconGrey,
                    ),
                  ),
                ),
                if (i < steps.length - 1)
                  Container(
                    width: 2,
                    height: _connectorHeight,
                    color: colors.borderDefault,
                  )
                else
                  const SizedBox(height: _connectorHeight),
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
                      _isSameLocalDay(entry.at, now)
                          ? l10n.orderTodayAt(formatters.time(entry.at))
                          : formatters.dateTime(entry.at),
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

  /// An older step carries its own date; only a step stamped today says so.
  bool _isSameLocalDay(DateTime value, DateTime now) {
    final local = value.toLocal();
    final today = now.toLocal();
    return local.year == today.year &&
        local.month == today.month &&
        local.day == today.day;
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
