import 'package:material_ui/material_ui.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/app_formatters.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/patient_request.dart';
import 'chosen_order_card_header.dart';

/// The order summary card: the attached prescription and the patient notes.
class ChosenOrderSummaryCard extends StatelessWidget {
  const ChosenOrderSummaryCard({
    required this.order,
    required this.onViewPrescription,
    super.key,
  });

  final ChosenOrder order;
  final VoidCallback onViewPrescription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ChosenOrderCardHeader(
            icon: AppIcons.prescription,
            title: l10n.orderSummaryTitle,
            subtitle: AppFormatters(Localizations.localeOf(context))
                .dateTime(order.request.createdAt),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.attachedPrescriptionTitle,
                      style: AppTypography.captionSemiBold.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.onePrescriptionImage,
                      style: AppTypography.captionSmall.copyWith(
                        color: colors.textGrey,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    InkWell(
                      onTap: onViewPrescription,
                      // Text height alone is a 20dp target; the floor pads
                      // the finger area without moving the label.
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AppDimensions.minTapTarget,
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.viewPrescriptionAction,
                          style: AppTypography.captionSemiBold.copyWith(
                            color: colors.textAccent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppNetworkImage(
                url: order.request.prescriptionImageUrl,
                width: 108,
                height: 78,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.surfaceAccent,
              borderRadius: AppRadius.card,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppIcon(
                  AppIcons.notes,
                  size: AppDimensions.iconXs,
                  color: colors.iconAccent,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.notesTitle,
                        style: AppTypography.labelSmall.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        order.request.patientNotes.isEmpty
                            ? l10n.noNotesText
                            : order.request.patientNotes,
                        style: AppTypography.bodyRegular.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
