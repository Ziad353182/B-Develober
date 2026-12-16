import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';

/// Where a signed-in pharmacist lands.
///
/// **Not in the approved design**: the design has no screen after a successful
/// sign-in, because the home screen belongs to a feature that has not been
/// built. So this screen borrows the composition the two registration result
/// screens use — `AppResultView`, the mint shape, the illustration, a pill, a
/// heading and a sentence — and says plainly that the home screen is missing.
///
/// Its artwork is built from the designer's own parts rather than invented:
/// see [AppImages.loginSuccess].
///
/// When the home screen exists, this page is deleted and the router sends an
/// active account there instead. Nothing else changes.
class LoginSuccessPage extends StatelessWidget {
  const LoginSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      showBackButton: false,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          // The same extra inset the registration result screens take, so the
          // three sit at one measure.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: AppResultView(
              illustration: AppResultIllustration.signedIn(
                l10n.loginSuccessIllustration,
              ),
              pillLabel: l10n.loginSuccessPill,
              status: AppStatus.success,
              title: l10n.loginSuccessTitle,
              message: l10n.loginSuccessMessage,
            ),
          ),
        ),
      ),
    );
  }
}
