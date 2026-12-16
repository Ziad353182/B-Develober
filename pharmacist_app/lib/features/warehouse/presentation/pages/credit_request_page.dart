import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/di/service_locator.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/app_formatters.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/warehouse.dart';
import '../../domain/warehouse_rules.dart';
import '../cubits/credit_request/credit_request_cubit.dart';

/// Screen 02 (Section 7): ask one warehouse to activate credit terms for
/// this pharmacy. Screens 03 (sent) and 04 (send failed) are views of this
/// page, swapped in by the credit-request cubit state so a retry keeps the
/// entered note.
class CreditRequestPage extends StatefulWidget {
  const CreditRequestPage({
    required this.warehouseId,
    required this.onBackToPayment,
    super.key,
  });

  final String warehouseId;

  /// Returns from the form, and from the success view, towards payment.
  /// Supplied by the router so this page stays testable without a
  /// navigation stack.
  final VoidCallback onBackToPayment;

  @override
  State<CreditRequestPage> createState() => _CreditRequestPageState();
}

class _CreditRequestPageState extends State<CreditRequestPage> {
  // Bounds the note until the backend confirms its real limit; recorded
  // as an open backend question in the warehouse wave report.
  static const int _noteMaxLength = 500;

  late final CreditRequestCubit _cubit;
  final TextEditingController _noteController = TextEditingController();

  bool _errorDismissed = false;

  @override
  void initState() {
    super.initState();
    _cubit = serviceLocator<CreditRequestCubit>()..load(widget.warehouseId);
  }

  @override
  void dispose() {
    _noteController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreditRequestCubit, CreditRequestState>(
      bloc: _cubit,
      listener: (context, state) {
        if (state is CreditRequestSubmitting && _errorDismissed) {
          setState(() => _errorDismissed = false);
        }
      },
      child: BlocBuilder<CreditRequestCubit, CreditRequestState>(
        bloc: _cubit,
        builder: (context, state) {
          if (state is CreditRequestSuccess) {
            return _CreditSuccessView(onBackToPayment: widget.onBackToPayment);
          }
          if (state is CreditRequestFailure && !_errorDismissed) {
            final failureState = state;
            return _CreditErrorView(
              onRetry: () => _cubit.retry(
                warehouseId: widget.warehouseId,
                creditStatus: failureState.creditStatus,
              ),
              onCancel: () => setState(() => _errorDismissed = true),
            );
          }
          return _formScaffold(state);
        },
      ),
    );
  }

  Widget _formScaffold(CreditRequestState state) {
    final l10n = context.l10n;
    final warehouse = _cubit.warehouse;
    final blocked =
        warehouse != null &&
        CreditRequestRule.isBlocked(warehouse.creditStatus);

    return AppScaffold(
      title: l10n.creditRequestTitle,
      backIcon: AppIcons.back,
      onBack: widget.onBackToPayment,
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppButton.filled(
            label: l10n.sendCreditRequestAction,
            isLoading: state is CreditRequestSubmitting,
            onPressed: warehouse == null || blocked
                ? null
                : () => _cubit.submit(
                    warehouseId: widget.warehouseId,
                    creditStatus: warehouse.creditStatus,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: AppButton.text(
              label: l10n.backToPaymentAction,
              onPressed: widget.onBackToPayment,
            ),
          ),
        ],
      ),
      body: state is CreditRequestLoadError
          ? AppMessageState.forFailure(
              failure: state.failure,
              context: context,
              onRetry: () => _cubit.load(widget.warehouseId),
            )
          : warehouse == null
          ? _skeletonForm()
          : _formList(
              warehouse,
              blocked: blocked,
              isSubmitting: state is CreditRequestSubmitting,
            ),
    );
  }

  // The loaded form's shape with placeholder data, so the summary card,
  // note field and notice land where the skeleton stood.
  Widget _skeletonForm() {
    return AppSkeleton(
      child: _formList(
        const Warehouse(
          id: 'wh-000',
          name: 'مخزن النور الطبي',
          distanceKm: 6.2,
          coversArea: 'القاهرة والجيزة',
          creditStatus: CreditStatus.notActivated,
        ),
        blocked: false,
        isSubmitting: false,
      ),
    );
  }

  Widget _formList(
    Warehouse warehouse, {
    required bool blocked,
    required bool isSubmitting,
  }) {
    final l10n = context.l10n;
    final info = AppStatus.info.resolve(context);

    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      children: <Widget>[
        _WarehouseSummaryCard(warehouse: warehouse),
        if (blocked) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          AppStatusBanner(
            message: warehouse.creditStatus == CreditStatus.active
                ? l10n.creditBlockedActiveMessage
                : l10n.creditBlockedRequestedMessage,
            status: warehouse.creditStatus == CreditStatus.active
                ? AppStatus.success
                : AppStatus.info,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: l10n.creditNotesLabel,
          hint: l10n.creditNotesHint,
          controller: _noteController,
          maxLines: 4,
          maxLength: _noteMaxLength,
          // Frozen while a send runs, matching the cubit guard: a note
          // change mid-send must not slip past the duplicate check.
          enabled: !blocked && !isSubmitting,
          onChanged: _cubit.setNote,
        ),
        const SizedBox(height: AppSpacing.lg),
        // The design draws this notice centered with no glyph, so it is
        // painted from the info palette instead of the banner widget.
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: info.background,
            borderRadius: AppRadius.card,
            border: Border.all(color: info.border),
          ),
          child: Text(
            l10n.creditInfoMessage,
            textAlign: TextAlign.center,
            style: AppTypography.bodyRegular.copyWith(color: info.foreground),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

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
      body: Align(
        alignment: const Alignment(0, 0.55),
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
      body: Align(
        alignment: const Alignment(0, 0.55),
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
