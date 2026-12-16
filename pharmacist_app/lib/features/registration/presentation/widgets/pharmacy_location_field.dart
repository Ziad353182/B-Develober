import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';

/// The row that sends the pharmacist to the map.
///
/// The design draws one state — the invitation — and no selected state,
/// because the map screen it opens has not been designed either. The row is
/// therefore the invitation and the tap is wired to a callback; what happens
/// on the other side is the map feature's to decide.
class PharmacyLocationField extends StatelessWidget {
  const PharmacyLocationField({
    required this.onTap,
    this.enabled = true,
    super.key,
  });

  final VoidCallback onTap;

  /// False while the form is submitting, like every other control on it.
  final bool enabled;

  /// The tile behind the pin, and the pin inside it. Measured from the
  /// design; nothing else in the app is either size.
  static const double _pinTileSize = 40;
  static const double _pinSize = 22;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.registrationLocationLabel,
          style: AppTypography.labelSemiBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          button: true,
          enabled: enabled,
          label: l10n.registrationLocationTitle,
          hint: l10n.registrationLocationSubtitle,
          child: ExcludeSemantics(
            child: AppCard(
              onTap: enabled ? onTap : null,
              padding: const EdgeInsets.all(AppSpacing.sm),
              showShadow: false,
              child: Row(
                children: <Widget>[
                  Container(
                    height: _pinTileSize,
                    width: _pinTileSize,
                    decoration: const BoxDecoration(
                      color: AppColors.actionPrimaryTint,
                      borderRadius: AppRadius.allSm,
                    ),
                    child: Center(
                      child: AppIcon(
                        AppIcons.location,
                        size: _pinSize,
                        color: colors.iconAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.registrationLocationTitle,
                          style: AppTypography.labelMedium.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.registrationLocationSubtitle,
                          style: AppTypography.captionRegular.copyWith(
                            color: colors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppIcon(
                    AppIcons.chevronEnd,
                    size: AppDimensions.iconSm,
                    color: colors.iconGrey,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
