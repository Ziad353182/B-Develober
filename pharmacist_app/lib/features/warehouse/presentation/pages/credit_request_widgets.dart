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
      width: AppDimensions.minTapTarget,
      height: AppDimensions.minTapTarget,
      decoration: BoxDecoration(
        color: colors.surfaceAccent,
        borderRadius: AppRadius.card,
      ),
      child: Center(
        child: AppIcon(
          AppIcons.factory,
          size: AppDimensions.iconMd,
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
            style: AppTypography.subtitleLarge.copyWith(
              color: colors.textPrimary,
            ),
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
    final pill = AppStatusPill(label: badgeLabel, status: badgeStatus);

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
                    const SizedBox(width: AppSpacing.md),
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
              const SizedBox(width: AppSpacing.md),
              texts,
              const SizedBox(width: AppSpacing.sm),
              Flexible(child: pill),
            ],
          );
        },
      ),
    );
  }
}

/// The outcome illustration over the success and error titles. It fades
/// in while rising a short step, and under reduced motion it is simply
/// there: motion the pharmacist asked the device to remove stays removed.
class _CreditIllustration extends StatefulWidget {
  const _CreditIllustration({
    required this.asset,
    required this.semanticLabel,
    super.key,
  });

  final String asset;
  final String semanticLabel;

  @override
  State<_CreditIllustration> createState() => _CreditIllustrationState();
}

class _CreditIllustrationState extends State<_CreditIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: Image.asset(
        widget.asset,
        width: 200,
        semanticLabel: widget.semanticLabel,
      ),
      builder: (context, child) => Opacity(
        opacity: _controller.value,
        child: Transform.translate(
          offset: Offset(0, AppSpacing.md * (1 - _controller.value)),
          child: child,
        ),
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
            _CreditIllustration(
              key: const ValueKey('creditIllustrationSuccess'),
              asset: 'assets/illustrations/credit_request_success.png',
              semanticLabel: l10n.creditRequestSuccessTitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.creditRequestSuccessTitle,
              textAlign: TextAlign.center,
              style: AppTypography.pageTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.creditRequestSuccessMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            ),
            const SizedBox(height: AppSpacing.xl),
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
            _CreditIllustration(
              key: const ValueKey('creditIllustrationFailure'),
              asset: 'assets/illustrations/credit_request_failure.png',
              semanticLabel: l10n.creditRequestErrorTitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.creditRequestErrorTitle,
              textAlign: TextAlign.center,
              style: AppTypography.pageTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.creditRequestErrorMessage,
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

/// Keeps the success and failure cards at the design's lower-centre
/// alignment while letting them scroll on short screens or large text.
class _CenteredScrollBody extends StatelessWidget {
  const _CenteredScrollBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Align(alignment: const Alignment(0, 0.55), child: child),
        ),
      ),
    );
  }
}
