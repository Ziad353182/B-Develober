import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/di/service_locator.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/app_formatters.dart';
import '../../../../../core/presentation/widgets/widgets.dart';
import '../../../../../core/theme/tokens/tokens.dart';
import '../../domain/patient_request.dart';
import '../../domain/patient_request_rules.dart';
import '../cubits/send_offer/send_offer_cubit.dart';

/// Screen 03: review one prescription and reply with availability, price and
/// a note. Screens 04 (sent) and 05 (send failed) are views of this page,
/// swapped in by the send-offer cubit state so a retry keeps every field.
class PatientRequestDetailsPage extends StatefulWidget {
  const PatientRequestDetailsPage({
    required this.requestId,
    required this.onOpenChosenOrder,
    this.onBack,
    super.key,
  });

  final String requestId;

  /// Opens the chosen-order screen for this request after a successful send.
  final ValueChanged<String> onOpenChosenOrder;

  /// Header back action supplied by the router. Null in tests, where the
  /// scaffold shows its own back button only when a pop is possible; on a
  /// cold deep link the router passes the parent route instead.
  final VoidCallback? onBack;

  @override
  State<PatientRequestDetailsPage> createState() =>
      _PatientRequestDetailsPageState();
}

class _PatientRequestDetailsPageState extends State<PatientRequestDetailsPage> {
  late final SendOfferCubit _cubit;
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _errorDismissed = false;

  @override
  void initState() {
    super.initState();
    _cubit = serviceLocator<SendOfferCubit>(param1: widget.requestId)..load();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _noteController.dispose();
    _cubit.close();
    super.dispose();
  }

  bool _isSendFailureView(SendOfferState state) {
    return state is SendOfferFailure &&
        state.failure != null &&
        state.failure is! ValidationFailure &&
        !_errorDismissed;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SendOfferCubit, SendOfferState>(
      bloc: _cubit,
      listener: (context, state) {
        if (state is SendOfferSubmitting && _errorDismissed) {
          setState(() => _errorDismissed = false);
        }
      },
      child: BlocBuilder<SendOfferCubit, SendOfferState>(
        bloc: _cubit,
        builder: (context, state) {
          if (state is SendOfferSuccess) {
            return _SendSuccessView(
              onViewRequest: () => widget.onOpenChosenOrder(widget.requestId),
            );
          }
          if (_isSendFailureView(state)) {
            return _SendErrorView(
              onRetry: () => _cubit.retry(),
              onCancel: () => setState(() => _errorDismissed = true),
            );
          }
          return _formScaffold(state);
        },
      ),
    );
  }

  Widget _formScaffold(SendOfferState state) {
    final l10n = context.l10n;
    final request = _cubit.request;

    return AppScaffold(
      title: l10n.requestDetailsTitle,
      onBack: widget.onBack,
      bottomBar: AppButton.filled(
        label: l10n.sendOfferAction,
        isLoading: state is SendOfferSubmitting,
        onPressed: request == null ? null : () => _cubit.submit(),
      ),
      body: state is SendOfferLoadError
          ? AppMessageState.forFailure(
              failure: state.failure,
              context: context,
              onRetry: () => _cubit.load(),
            )
          : request == null
          ? _skeletonForm()
          : _DetailsForm(
              request: request,
              state: state,
              priceController: _priceController,
              noteController: _noteController,
              onSelectAvailability: _selectAvailability,
              onPriceChanged: _cubit.setPriceText,
              onNoteChanged: _cubit.setNote,
            ),
    );
  }

  // The loaded form's shape with a placeholder request, so the prescription
  // card, notes and reply fields land where the skeleton stood.
  Widget _skeletonForm() {
    final now = DateTime.now();
    return AppSkeleton(
      child: _DetailsForm(
        request: PatientRequest(
          id: 'req-001',
          createdAt: now.subtract(const Duration(minutes: 28)),
          responseDeadline: now.add(const Duration(minutes: 42)),
          area: 'مدينة نصر',
          distanceKm: 1.8,
          prescriptionImageUrl:
              'https://example.invalid/prescriptions/req-001.jpg',
          patientNotes: 'المريض يحتاج الدواء اليوم قبل الساعة الثانية ظهرا',
          status: RequestStatus.newRequest,
        ),
        state: const SendOfferEditing(),
        priceController: _priceController,
        noteController: _noteController,
        onSelectAvailability: _selectAvailability,
        onPriceChanged: _cubit.setPriceText,
        onNoteChanged: _cubit.setNote,
      ),
    );
  }

  void _selectAvailability(Availability availability) {
    // A price belongs to the full-availability offer only; carrying one into
    // a partial or unavailable reply would break the pricing rule.
    if (!OfferPricingRule.isTotalPriceRequired(availability)) {
      _priceController.clear();
      _cubit.setPriceText('');
    }
    _cubit.selectAvailability(availability);
  }
}

/// The attached prescription, patient notes and the reply form.
class _DetailsForm extends StatelessWidget {
  const _DetailsForm({
    required this.request,
    required this.state,
    required this.priceController,
    required this.noteController,
    required this.onSelectAvailability,
    required this.onPriceChanged,
    required this.onNoteChanged,
  });

  final PatientRequest request;
  final SendOfferState state;
  final TextEditingController priceController;
  final TextEditingController noteController;
  final ValueChanged<Availability> onSelectAvailability;
  final ValueChanged<String> onPriceChanged;
  final ValueChanged<String> onNoteChanged;

  ({
    Availability? availability,
    OfferPriceViolation? violation,
    Failure? failure,
  })
  _partsOf(SendOfferState value) => switch (value) {
    SendOfferEditing(:final availability) => (
      availability: availability,
      violation: null,
      failure: null,
    ),
    SendOfferSubmitting(:final availability) => (
      availability: availability,
      violation: null,
      failure: null,
    ),
    SendOfferFailure(:final availability, :final violation, :final failure) => (
      availability: availability,
      violation: violation,
      failure: failure,
    ),
    SendOfferSuccess(:final offer) => (
      availability: offer.availability,
      violation: null,
      failure: null,
    ),
    SendOfferLoadingDetails() || SendOfferLoadError() => (
      availability: null,
      violation: null,
      failure: null,
    ),
  };

  String? _priceErrorText(BuildContext context) {
    final l10n = context.l10n;
    final parts = _partsOf(state);
    final violation = parts.violation;
    final failure = parts.failure;
    if (violation == OfferPriceViolation.missingTotalPrice) {
      return l10n.priceRequiredMessage;
    }
    if (violation == OfferPriceViolation.unexpectedTotalPrice) {
      return l10n.priceNotAllowedMessage;
    }
    if (violation == OfferPriceViolation.nonPositiveTotalPrice) {
      return l10n.pricePositiveMessage;
    }
    if (failure is ValidationFailure &&
        failure.fieldErrors.containsKey('totalPrice')) {
      return l10n.validationNumber;
    }
    return null;
  }

  String? _availabilityErrorText(BuildContext context) {
    final failure = _partsOf(state).failure;
    if (failure is ValidationFailure &&
        failure.fieldErrors.containsKey('availability')) {
      return context.l10n.availabilityRequiredMessage;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final formatters = AppFormatters(Localizations.localeOf(context));
    final availability = _partsOf(state).availability;
    final priceRequired =
        availability != null &&
        OfferPricingRule.isTotalPriceRequired(availability);
    // Frozen while a send runs, matching the cubit guard: an edit mid-send
    // must not slip past the duplicate check or lose the sent values.
    final isSubmitting = state is SendOfferSubmitting;

    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      children: <Widget>[
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.attachedPrescriptionTitle,
                style: AppTypography.subtitleLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.attachedPrescriptionHint,
                style: AppTypography.captionRegular.copyWith(
                  color: colors.textGrey,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  AppIcon(
                    AppIcons.location,
                    size: AppDimensions.iconSm,
                    color: colors.iconAccent,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    child: Text(
                      request.area,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.captionRegular.copyWith(
                        color: colors.textAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppIcon(
                    AppIcons.clock,
                    size: AppDimensions.iconSm,
                    color: colors.iconAccent,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    flex: 2,
                    child: Text(
                      formatters.dateTime(request.createdAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppTypography.captionRegular.copyWith(
                        color: colors.textGrey,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppNetworkImage(
                url: request.prescriptionImageUrl,
                height: 216,
                semanticLabel: l10n.attachedPrescriptionTitle,
              ),
            ],
          ),
        ),
        if (request.patientNotes.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceAccent,
              borderRadius: AppRadius.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppIcon(
                      AppIcons.attachment,
                      size: AppDimensions.iconSm,
                      color: colors.iconAccent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    // Flexible so the title wraps under the icon at a
                    // large text scale instead of overflowing the card.
                    Flexible(
                      child: Text(
                        l10n.patientNotesTitle,
                        style: AppTypography.subtitle.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  request.patientNotes,
                  style: AppTypography.bodyRegular.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.availabilityTitle,
          style: AppTypography.sectionHeading.copyWith(
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: _AvailabilityChip(
                label: l10n.availabilityFull,
                selected: availability == Availability.full,
                onTap: isSubmitting
                    ? null
                    : () => onSelectAvailability(Availability.full),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _AvailabilityChip(
                label: l10n.availabilityPartial,
                selected: availability == Availability.partial,
                onTap: isSubmitting
                    ? null
                    : () => onSelectAvailability(Availability.partial),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _AvailabilityChip(
                label: l10n.availabilityUnavailable,
                selected: availability == Availability.unavailable,
                onTap: isSubmitting
                    ? null
                    : () => onSelectAvailability(Availability.unavailable),
              ),
            ),
          ],
        ),
        if (_availabilityErrorText(context) != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _availabilityErrorText(context)!,
            style: AppTypography.captionRegular.copyWith(
              color: colors.error.foreground,
            ),
          ),
        ],
        // The price field is hidden unless a price is required, so a
        // price-not-allowed failure has no field to attach to; show it
        // under the availability choices instead.
        if (!priceRequired && _priceErrorText(context) != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _priceErrorText(context)!,
            style: AppTypography.captionRegular.copyWith(
              color: colors.error.foreground,
            ),
          ),
        ],
        if (priceRequired) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: l10n.prescriptionPriceLabel,
            hint: l10n.prescriptionPriceHint,
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            isRequired: true,
            enabled: !isSubmitting,
            errorText: _priceErrorText(context),
            onChanged: onPriceChanged,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: l10n.pharmacistNotesLabel,
          hint: l10n.pharmacistNotesHint,
          controller: noteController,
          maxLines: 4,
          enabled: !isSubmitting,
          onChanged: onNoteChanged,
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

/// One availability choice, drawn as the design's segmented pill.
class _AvailabilityChip extends StatelessWidget {
  const _AvailabilityChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pill,
        // The 48dp floor is the finger target; the painted pill keeps its
        // own floor inside it, so the segmented look stays as designed.
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTapTarget,
          ),
          alignment: Alignment.center,
          child: Container(
            // A floor, not a fixed height: at a large text scale the label
            // wraps to two lines and the pill grows with it, instead of
            // clipping the second line.
            constraints: const BoxConstraints(
              minHeight: AppDimensions.buttonHeightMedium,
            ),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? colors.surfaceAccent : colors.surfaceWhite,
              borderRadius: AppRadius.pill,
              border: Border.all(
                color: selected ? colors.borderBrand : colors.borderDefault,
              ),
            ),
            child: ExcludeSemantics(
              child: Text(
                label,
                style: AppTypography.bodySemiBold.copyWith(
                  color: selected ? colors.textAccent : colors.textGrey,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
