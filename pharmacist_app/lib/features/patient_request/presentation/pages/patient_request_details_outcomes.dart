part of 'patient_request_details_page.dart';

/// Screen 04: the reply was sent; the pharmacist now waits for the patient.
class _SendSuccessView extends StatelessWidget {
  const _SendSuccessView({required this.onViewRequest});

  final VoidCallback onViewRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AppScaffold(
      showBackButton: false,
      body: Align(
        alignment: const Alignment(0, 0.55),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.sendSuccessTitle,
              textAlign: TextAlign.center,
              style: AppTypography.pageTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.sendSuccessMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton.filled(
              label: l10n.viewRequestAction,
              onPressed: onViewRequest,
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: AppButton.text(
                label: l10n.backToOffersAction,
                onPressed: () => Navigator.of(context).pop(),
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
      body: Align(
        alignment: const Alignment(0, 0.55),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.sendFailureTitle,
              textAlign: TextAlign.center,
              style: AppTypography.pageTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.sendFailureMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton.filled(label: l10n.retrySendAction, onPressed: onRetry),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: AppButton.text(
                label: l10n.actionCancel,
                onPressed: onCancel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
