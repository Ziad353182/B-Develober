import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

part 'patient_request_details_form.dart';
part 'patient_request_details_outcomes.dart';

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
              onBack: widget.onBack,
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
