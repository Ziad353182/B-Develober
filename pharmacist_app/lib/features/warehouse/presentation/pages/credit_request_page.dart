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

part 'credit_request_widgets.dart';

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
              size: AppButtonSize.large,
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
        const SizedBox(height: AppSpacing.md),
        // The design draws this notice centered with no glyph, so it is
        // painted from the info palette instead of the banner widget.
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: info.background,
            borderRadius: AppRadius.card,
          ),
          // Painted in the foreground so the 1dp outline sits inside the
          // measured 70dp box instead of growing it by 2dp.
          foregroundDecoration: BoxDecoration(
            borderRadius: AppRadius.card,
            border: Border.all(color: info.border),
          ),
          child: Text(
            l10n.creditInfoMessage,
            textAlign: TextAlign.center,
            style: AppTypography.captionRegular.copyWith(
              color: info.foreground,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
