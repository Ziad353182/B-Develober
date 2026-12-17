part of 'credit_request_page.dart';

/// The warehouse the request targets, with its current credit standing.
class _WarehouseSummaryCard extends StatelessWidget {
  const _WarehouseSummaryCard({required this.warehouse});

  final Warehouse warehouse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final formatters = AppFormatters(Localizations.localeOf(context));
    final distance = formatters.distance(
      WarehouseDistanceRule.safeKm(warehouse.distanceKm) * 1000,
      metreUnit: l10n.requestDistanceMetre,
      kilometreUnit: l10n.requestDistanceKilometre,
    );

    final (badgeLabel, badgeStatus) = switch (warehouse.creditStatus) {
      CreditStatus.notActivated => (
        l10n.creditBadgeNotActivatedSummary,
        AppStatus.warning,
      ),
      CreditStatus.active => (l10n.creditBadgeActive, AppStatus.success),
      CreditStatus.requested => (l10n.creditBadgeRequested, AppStatus.info),
      CreditStatus.rejected => (l10n.creditBadgeRejected, AppStatus.error),
    };

    final iconTile = Container(
      width: AppDimensions.iconButtonSize,
      height: AppDimensions.iconButtonSize,
      decoration: const BoxDecoration(
        color: AppColors.actionPrimaryTint,
        borderRadius: AppRadius.card,
      ),
      child: Center(
        child: AppIcon(
          AppIcons.factory,
          size: AppDimensions.iconSm,
          color: colors.iconAccent,
        ),
      ),
    );
    final texts = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            warehouse.name,
            style: AppTypography.subtitle.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.warehouseCoverText(distance, warehouse.coversArea),
            style: AppTypography.captionRegular.copyWith(
              color: colors.textGrey,
            ),
          ),
        ],
      ),
    );
    final pill = AppStatusPill.chip(label: badgeLabel, status: badgeStatus);

    // The badge sits beside the name, as drawn, whenever the card is
    // wide enough for all three (375 phones included); below that it
    // drops under them instead of overflowing the row.
    return AppCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          if (constraints.maxWidth < 300 * scale) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    iconTile,
                    const SizedBox(width: AppSpacing.sm),
                    texts,
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(alignment: AlignmentDirectional.centerStart, child: pill),
              ],
            );
          }
          return Row(
            children: <Widget>[
              iconTile,
              const SizedBox(width: AppSpacing.sm),
              texts,
              const SizedBox(width: AppSpacing.sm),
              // Sized to its label: sharing the free space with the texts
              // squeezed the English label into an ellipsis.
              pill,
            ],
          );
        },
      ),
    );
  }
}

/// Screen 03: the activation request was sent; the warehouse replies
/// off-platform and the pharmacy is notified.
class _CreditSuccessView extends StatelessWidget {
  const _CreditSuccessView({required this.onBackToPayment});

  final VoidCallback onBackToPayment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AppScaffold(
      showBackButton: false,
      body: _CenteredScrollBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: ExcludeSemantics(
                child: Image.asset(
                  AppImages.creditRequestSuccess,
                  width: 200,
                  height: 158,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.creditRequestSuccessTitle,
              textAlign: TextAlign.center,
              style: AppTypography.headingSmall.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.creditRequestSuccessMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            ),
            const SizedBox(height: AppSpacing.xxxxxl),
            AppButton.filled(
              label: l10n.creditBackToPaymentAction,
              onPressed: onBackToPayment,
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 04: the send failed. Retry resubmits the kept note; cancel
/// returns to the form so the pharmacist can fix or abandon the request.
class _CreditErrorView extends StatelessWidget {
  const _CreditErrorView({required this.onRetry, required this.onCancel});

  final VoidCallback onRetry;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AppScaffold(
      showBackButton: false,
      body: _CenteredScrollBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: ExcludeSemantics(
                child: Image.asset(
                  AppImages.creditRequestFailure,
                  width: 200,
                  height: 158,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.creditRequestErrorTitle,
              textAlign: TextAlign.center,
              style: AppTypography.headingSmall.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.creditRequestErrorMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            ),
            const SizedBox(height: AppSpacing.xxxxxl),
            AppButton.filled(label: l10n.retrySendAction, onPressed: onRetry),
            // The gap stays at the measured 32dp. The small button keeps
            // its visual size; only its box grows to a 48dp tap target.
            const SizedBox(height: AppSpacing.xxl),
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

/// Keeps the success and failure cards centred while letting them scroll
/// on short screens or large text.
class _CenteredScrollBody extends StatelessWidget {
  const _CenteredScrollBody({required this.child});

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
