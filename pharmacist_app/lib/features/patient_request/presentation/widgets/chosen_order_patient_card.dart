import 'package:material_ui/material_ui.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/patient_request.dart';
import 'chosen_order_card_header.dart';

/// The patient details card, gated by the contact rule: the fields render
/// only once the patient has chosen this pharmacy.
class ChosenOrderPatientCard extends StatelessWidget {
  const ChosenOrderPatientCard({
    required this.order,
    required this.canRevealContact,
    super.key,
  });

  final ChosenOrder order;
  final bool canRevealContact;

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
            icon: AppIcons.profile,
            title: l10n.patientInfoTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!canRevealContact)
            Text(
              l10n.contactHiddenMessage,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            )
          else ...<Widget>[
            _PatientField(
              label: l10n.patientNameLabel,
              value: order.patientName,
            ),
            const SizedBox(height: AppSpacing.sm),
            const AppDivider.full(),
            const SizedBox(height: AppSpacing.sm),
            _PatientField(
              label: l10n.patientPhoneLabel,
              value: order.patientPhone,
            ),
            const SizedBox(height: AppSpacing.sm),
            const AppDivider.full(),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: _PatientField(
                    label: l10n.patientAddressLabel,
                    value: order.patientAddress,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // Opening the map waits on a maps package decision, so
                // the action renders disabled (grey label, no tap
                // handling) instead of swallowing taps silently.
                // Flexible so the label wraps under the address
                // instead of pushing the row past the card edge on
                // narrow screens.
                Flexible(
                  child: Text(
                    l10n.openOnMapAction,
                    textAlign: TextAlign.end,
                    style: AppTypography.bodySemiBold.copyWith(
                      color: colors.textGrey,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One labelled patient detail line.
class _PatientField extends StatelessWidget {
  const _PatientField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.captionRegular.copyWith(color: colors.textGrey),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          value,
          style: AppTypography.subtitle.copyWith(color: colors.textPrimary),
        ),
      ],
    );
  }
}
