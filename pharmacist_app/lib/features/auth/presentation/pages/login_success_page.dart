import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';

/// Where a signed-in pharmacist lands.
///
/// **Not in the approved design**, and deliberately plain because of it. The
/// design has no screen after a successful sign-in — the home screen belongs
/// to a feature that has not been built — and an invented illustration would
/// be a design decision taken in code. So this screen is the composition the
/// two result screens already use (status mark, pill, heading, sentence),
/// drawn from the icon vocabulary rather than from new artwork, and it says
/// plainly that the home screen is missing.
///
/// When the home screen exists, this page is deleted and the router sends an
/// active account there instead. Nothing else changes.
class LoginSuccessPage extends StatelessWidget {
  const LoginSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AppScaffold(
      showBackButton: false,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppAnimatedStatusIcon(
                status: AppStatus.success,
                size: AppDimensions.iconXl,
                showBackground: true,
                semanticLabel: l10n.loginSuccessIllustration,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppStatusPill(
                label: l10n.loginSuccessPill,
                status: AppStatus.success,
                showDot: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.loginSuccessTitle,
                textAlign: TextAlign.center,
                style: AppTypography.headingSmall.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.loginSuccessMessage,
                textAlign: TextAlign.center,
                style: AppTypography.labelRegular.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
