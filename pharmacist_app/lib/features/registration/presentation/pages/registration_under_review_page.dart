import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../widgets/registration_result_view.dart';

/// Where a submitted registration lands while the administration decides.
///
/// A terminal screen: it offers nothing to do, because there is nothing the
/// pharmacist can do until the decision arrives. It carries no back button
/// for the same reason — the form behind it has already been sent.
class RegistrationUnderReviewPage extends StatelessWidget {
  const RegistrationUnderReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppScaffold(
      showBackButton: false,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          // The design insets this screen's column eight points further than
          // the page margin the scaffold applies.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: RegistrationResultView(
              illustration: RegistrationIllustration.underReview(
                l10n.registrationUnderReviewIllustration,
              ),
              pillLabel: l10n.registrationUnderReviewPill,
              status: AppStatus.warning,
              title: l10n.registrationUnderReviewTitle,
              message: l10n.registrationUnderReviewMessage,
            ),
          ),
        ),
      ),
    );
  }
}
