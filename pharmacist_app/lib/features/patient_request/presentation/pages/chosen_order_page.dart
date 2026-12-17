import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/di/service_locator.dart';
import '../../../../../app/router/app_routes.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/patient_request.dart';
import '../../domain/patient_request_rules.dart';
import '../cubits/chosen_order/chosen_order_cubit.dart';
import '../widgets/chosen_order_card_header.dart';
import '../widgets/chosen_order_chat_sheet.dart';
import '../widgets/chosen_order_patient_card.dart';
import '../widgets/chosen_order_summary_card.dart';
import '../widgets/chosen_order_timeline.dart';

/// Screen 06: an order the patient chose this pharmacy for. The timeline
/// advances one step at a time, the summary reuses the request facts, and the
/// patient card stays gated by the contact rule in the cubit state.
class ChosenOrderPage extends StatefulWidget {
  const ChosenOrderPage({
    required this.requestId,
    this.onViewPrescription,
    this.onBack,
    super.key,
  });

  final String requestId;

  /// Header back action supplied by the router for a cold deep link, where
  /// there is nothing underneath to pop to.
  final VoidCallback? onBack;

  /// Opens the prescription again from the summary card. Defaults to the
  /// details route when the router does not supply one.
  final VoidCallback? onViewPrescription;

  @override
  State<ChosenOrderPage> createState() => _ChosenOrderPageState();
}

class _ChosenOrderPageState extends State<ChosenOrderPage> {
  late final ChosenOrderCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = serviceLocator<ChosenOrderCubit>()..load(widget.requestId);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Advance/chat action failures land in the loaded state; say them out
    // loud here instead of letting them pass silently.
    return BlocListener<ChosenOrderCubit, ChosenOrderState>(
      bloc: _cubit,
      listenWhen: (previous, current) =>
          current is ChosenOrderLoaded &&
          current.actionFailure != null &&
          (previous is! ChosenOrderLoaded ||
              previous.actionFailure != current.actionFailure),
      listener: (context, state) => AppSnackBar.failure(
        context,
        (state as ChosenOrderLoaded).actionFailure!,
      ),
      child: BlocBuilder<ChosenOrderCubit, ChosenOrderState>(
        bloc: _cubit,
        builder: (context, state) {
          return switch (state) {
            ChosenOrderInitial() || ChosenOrderLoading() => _skeletonScaffold(),
            ChosenOrderError(:final failure) => AppScaffold(
              title: context.l10n.requestDetailsTitle,
              onBack: widget.onBack,
              body: AppMessageState.forFailure(
                failure: failure,
                context: context,
                onRetry: () => _cubit.retry(),
              ),
            ),
            ChosenOrderLoaded loaded => _loadedScaffold(
              loaded.order,
              loaded.messages,
              loaded.canRevealContact,
            ),
          };
        },
      ),
    );
  }

  Widget _loadedScaffold(
    ChosenOrder order,
    List<ChatMessage> messages,
    bool canRevealContact,
  ) {
    final l10n = context.l10n;
    final next = OrderProgressionRule.nextStatus(order.currentStatus);
    final patientMessages = messages
        .where((message) => message.sender == ChatSender.patient)
        .length;

    return AppScaffold(
      title: l10n.requestDetailsTitle,
      onBack: widget.onBack,
      actions: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          child: AppIconButton(
            key: const Key('chosenOpenChat'),
            icon: AppIcons.chat,
            tooltip: l10n.chatOpenTooltip,
            badgeCount: patientMessages == 0 ? null : patientMessages,
            showBorder: true,
            onPressed: () => _openChat(order),
          ),
        ),
      ],
      bottomBar: AppButton.filled(
        label: _statusLabel(next ?? order.currentStatus),
        onPressed: next == null ? null : () => _cubit.advanceStatus(),
      ),
      body: _loadedBody(
        order,
        canRevealContact,
        onViewPrescription:
            widget.onViewPrescription ??
            () => context.push(AppRoutes.requestDetailsPath(widget.requestId)),
      ),
    );
  }

  // The loaded body with a placeholder order, so the timeline, summary and
  // patient cards land where the skeleton stood.
  Widget _loadedBody(
    ChosenOrder order,
    bool canRevealContact, {
    required VoidCallback onViewPrescription,
  }) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      children: <Widget>[
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ChosenOrderCardHeader(
                icon: AppIcons.prescription,
                title: l10n.orderStatusTitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: AppRadius.card,
                ),
                child: ChosenOrderTimeline(order: order),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ChosenOrderSummaryCard(
          order: order,
          onViewPrescription: onViewPrescription,
        ),
        const SizedBox(height: AppSpacing.xl),
        ChosenOrderPatientCard(
          order: order,
          canRevealContact: canRevealContact,
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  // The loaded scaffold's shape with a placeholder order, so the cards land
  // where the skeleton stood.
  Widget _skeletonScaffold() {
    final now = DateTime.now();
    final order = ChosenOrder(
      request: PatientRequest(
        id: 'req-001',
        createdAt: now.subtract(const Duration(minutes: 28)),
        responseDeadline: now.add(const Duration(minutes: 42)),
        area: 'مدينة نصر',
        distanceKm: 1.8,
        prescriptionImageUrl:
            'https://example.invalid/prescriptions/req-001.jpg',
        patientNotes: 'المريض يحتاج الدواء اليوم قبل الساعة الثانية ظهرا',
        status: RequestStatus.chosen,
      ),
      patientName: 'أحمد محمود',
      patientPhone: '01001234567',
      patientAddress: 'شارع الطيران، مدينة نصر، القاهرة',
      latitude: 30.05,
      longitude: 31.24,
      timeline: <OrderTimelineEntry>[
        OrderTimelineEntry(
          status: RequestStatus.chosen,
          at: now.subtract(const Duration(minutes: 10)),
        ),
      ],
    );

    return AppScaffold(
      title: context.l10n.requestDetailsTitle,
      onBack: widget.onBack,
      body: AppSkeleton(
        child: _loadedBody(order, true, onViewPrescription: () {}),
      ),
    );
  }

  String _statusLabel(RequestStatus status) {
    final l10n = context.l10n;
    return switch (status) {
      RequestStatus.chosen => l10n.orderStatusChosen,
      RequestStatus.preparing => l10n.orderStatusPreparing,
      RequestStatus.readyForPickup => l10n.orderStatusReady,
      RequestStatus.delivered => l10n.orderStatusDelivered,
      RequestStatus.newRequest => l10n.requestFilterNew,
      RequestStatus.cancelled => l10n.requestFilterCancelled,
    };
  }

  void _openChat(ChosenOrder order) {
    AppBottomSheet.show<void>(
      context,
      title: context.l10n.chatTitle(order.patientName),
      builder: (sheetContext) => BlocProvider.value(
        value: _cubit,
        child: const ChosenOrderChatSheet(),
      ),
    );
  }
}
