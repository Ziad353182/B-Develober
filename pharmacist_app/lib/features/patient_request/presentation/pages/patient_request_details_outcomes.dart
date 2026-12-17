part of 'patient_request_details_page.dart';

/// Screen 04: the reply was sent; the pharmacist now waits for the patient.
class _SendSuccessView extends StatelessWidget {
  const _SendSuccessView({required this.onViewRequest, this.onBack});

  final VoidCallback onViewRequest;

  /// Router-supplied back action; on a cold deep link there is no route to pop.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AppScaffold(
      showBackButton: false,
      body: _CenteredOutcomeBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: ExcludeSemantics(
                child: SvgPicture.asset(
                  AppImages.sendOfferSuccess,
                  width: 200,
                  height: 160,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.sendSuccessTitle,
              textAlign: TextAlign.center,
              style: AppTypography.headingSmall.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.sendSuccessMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            AppButton.filled(
              label: l10n.viewRequestAction,
              onPressed: onViewRequest,
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: AppButton.text(
                label: l10n.backToOffersAction,
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                size: AppButtonSize.large,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 05: the send failed. Retry resubmits the kept form data; cancel
/// returns to the form so the pharmacist can fix or abandon the reply.
class _SendErrorView extends StatelessWidget {
  const _SendErrorView({required this.onRetry, required this.onCancel});

  final VoidCallback onRetry;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AppScaffold(
      showBackButton: false,
      body: _CenteredOutcomeBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: ExcludeSemantics(
                child: SvgPicture.asset(
                  AppImages.sendOfferFailure,
                  width: 200,
                  height: 160,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.sendFailureTitle,
              textAlign: TextAlign.center,
              style: AppTypography.headingSmall.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.sendFailureMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            AppButton.filled(label: l10n.retrySendAction, onPressed: onRetry),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSpacing.xxxxl),
                child: AppButton.text(
                  label: l10n.actionCancel,
                  onPressed: onCancel,
                  size: AppButtonSize.small,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centres the outcome group on tall screens and lets it scroll on short
/// ones, so the illustration can never push the actions off the surface.
class _CenteredOutcomeBody extends StatelessWidget {
  const _CenteredOutcomeBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Align(child: child),
        ),
      ),
    );
  }
}
