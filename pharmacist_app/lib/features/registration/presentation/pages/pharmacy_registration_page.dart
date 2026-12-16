import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message_resolver.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/state/submission_state.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../../../../core/validation/input_formatters.dart';
import '../../../../core/validation/validators.dart';
import '../../data/datasources/registration_fields.dart';
import '../../domain/entities/registration_outcome.dart';
import '../cubit/registration_cubit.dart';
import '../cubit/registration_state.dart';
import '../widgets/licence_upload_field.dart';
import '../widgets/pharmacy_location_field.dart';

/// The pharmacy registration form.
///
/// The first screen of the pharmacist application: a pharmacy gives its
/// details, attaches its practice licence, and waits for the administration
/// to approve it before search and purchasing are available.
class PharmacyRegistrationPage extends StatelessWidget {
  const PharmacyRegistrationPage({
    required this.onSubmitted,
    required this.onSignInRequested,
    super.key,
  });

  /// Where a completed submission goes. Supplied by the router so the screen
  /// does not have to know which result it produced a route for.
  final void Function(RegistrationOutcome outcome) onSubmitted;

  /// Opens the sign-in screen, which belongs to the authentication feature.
  final VoidCallback onSignInRequested;

  @override
  Widget build(BuildContext context) => _RegistrationView(
    onSubmitted: onSubmitted,
    onSignInRequested: onSignInRequested,
  );
}

class _RegistrationView extends StatefulWidget {
  const _RegistrationView({
    required this.onSubmitted,
    required this.onSignInRequested,
  });

  final void Function(RegistrationOutcome outcome) onSubmitted;
  final VoidCallback onSignInRequested;

  @override
  State<_RegistrationView> createState() => _RegistrationViewState();
}

class _RegistrationViewState extends State<_RegistrationView> {
  /// The gap the design leaves between the status bar and the title. Taken
  /// from the file, where the column starts 86 below the status bar it draws;
  /// expressed as two steps of the scale rather than as the raw number.
  static const double _contentTopInset = AppSpacing.xxxxxl + AppSpacing.xl;

  /// The design puts 48 above the terms row and 16 below it. `AppCheckboxTile`
  /// pads itself by 8 top and bottom to keep its tap target legal, so the gaps
  /// around it are 8 shorter here and the drawn rhythm is the drawn rhythm.
  static const double _gapAboveTerms = AppSpacing.xxxl;
  static const double _gapBelowTerms = AppSpacing.xs;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  late final TextEditingController _pharmacyName;
  late final TextEditingController _pharmacistName;
  late final TextEditingController _phone;
  late final TextEditingController _licenceNumber;
  late final TextEditingController _password;

  @override
  void initState() {
    super.initState();
    // Seeded from the cubit rather than started empty: the cubit outlives
    // this screen, so a pharmacist who was sent back to correct one field
    // returns to the form they filled in, not to a blank one.
    final state = context.read<RegistrationCubit>().state;
    _pharmacyName = TextEditingController(text: state.pharmacyName);
    _pharmacistName = TextEditingController(text: state.pharmacistName);
    _phone = TextEditingController(text: state.phone);
    _licenceNumber = TextEditingController(text: state.licenceNumber);
    _password = TextEditingController(text: state.password);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _pharmacyName.dispose();
    _pharmacistName.dispose();
    _phone.dispose();
    _licenceNumber.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    context.dismissKeyboard();
    context.read<RegistrationCubit>().submit(
      isFormValid: _formKey.currentState?.validate() ?? false,
    );
  }

  /// Brings the failure banner into view. A message at the top of a form the
  /// pharmacist has scrolled to the bottom of is a message nobody reads.
  void _scrollToTop() {
    if (!_scrollController.hasClients) {
      return;
    }
    _scrollController.animateTo(
      0,
      duration: AppDurations.medium,
      curve: Curves.easeOut,
    );
  }

  void _onSubmissionChanged(BuildContext context, RegistrationState state) {
    final outcome = state.outcome;

    if (state.submission.isSucceeded && outcome != null) {
      // Put the form back to rest first: coming back to this screen must not
      // navigate away from it again.
      context.read<RegistrationCubit>().acknowledgeSubmission();
      widget.onSubmitted(outcome);
      return;
    }

    if (state.submission.isFailed) {
      _scrollToTop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final validators = Validators(l10n);

    return BlocConsumer<RegistrationCubit, RegistrationState>(
      listenWhen: (previous, current) =>
          previous.submission != current.submission,
      listener: _onSubmissionChanged,
      builder: (context, state) {
        final cubit = context.read<RegistrationCubit>();

        return AppScaffold(
          showBackButton: false,
          body: AppKeyboardDismisser(
            child: Form(
              key: _formKey,
              autovalidateMode: state.hasAttemptedSubmit
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: SingleChildScrollView(
                controller: _scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const SizedBox(height: _contentTopInset),
                    Text(
                      l10n.registrationTitle,
                      style: AppTypography.headingSmall.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.registrationSubtitle,
                      style: AppTypography.labelRegular.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxxxl),
                    _SubmissionFailureBanner(
                      submission: state.submission,
                      onRetry: _submit,
                      onDismiss: cubit.dismissFailure,
                    ),
                    AppTextField(
                      label: l10n.registrationPharmacyNameLabel,
                      hint: l10n.registrationPharmacyNameHint,
                      controller: _pharmacyName,
                      onChanged: cubit.pharmacyNameChanged,
                      validator: validators.required,
                      errorText:
                          state.fieldErrors[RegistrationFields.pharmacyName],
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      enabled: !state.isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      label: l10n.registrationPharmacistNameLabel,
                      hint: l10n.registrationPharmacistNameHint,
                      controller: _pharmacistName,
                      onChanged: cubit.pharmacistNameChanged,
                      validator: validators.required,
                      errorText:
                          state.fieldErrors[RegistrationFields.pharmacistName],
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      enabled: !state.isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      label: l10n.registrationPhoneLabel,
                      hint: l10n.registrationPhoneHint,
                      controller: _phone,
                      onChanged: cubit.phoneChanged,
                      validator: validators.phone,
                      errorText: state.fieldErrors[RegistrationFields.phone],
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: AppInputFormatters.phone,
                      // Read left to right in Arabic too.
                      forceLtr: true,
                      enabled: !state.isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      label: l10n.registrationLicenceNumberLabel,
                      hint: l10n.registrationLicenceNumberHint,
                      controller: _licenceNumber,
                      onChanged: cubit.licenceNumberChanged,
                      // Required and nothing more: no licence number format is
                      // documented, and a pattern invented here would reject
                      // numbers the registry issues.
                      validator: validators.required,
                      errorText:
                          state.fieldErrors[RegistrationFields.licenceNumber],
                      textInputAction: TextInputAction.next,
                      // A registry code is not a word: correcting it or
                      // offering completions for it can only do harm.
                      autocorrect: false,
                      enableSuggestions: false,
                      forceLtr: true,
                      enabled: !state.isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    LicenceUploadField(
                      document: state.licenceDocument,
                      isPicking: state.isPickingLicence,
                      // Frozen while the form is in flight, like every other
                      // control on it: changing the attachment after the
                      // request has left changes nothing but what the screen
                      // claims was sent.
                      enabled: !state.isSubmitting,
                      onPick: cubit.pickLicenceDocument,
                      onRemove: cubit.removeLicenceDocument,
                      errorText:
                          state.fieldErrors[RegistrationFields.licenceDocument],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    PharmacyLocationField(
                      enabled: !state.isSubmitting,
                      onTap: () =>
                          AppSnackBar.info(context, l10n.demoMapScreenPending),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPasswordField(
                      label: l10n.registrationPasswordLabel,
                      hint: l10n.registrationPasswordHint,
                      controller: _password,
                      onChanged: cubit.passwordChanged,
                      validator: validators.password,
                      errorText: state.fieldErrors[RegistrationFields.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      enabled: !state.isSubmitting,
                    ),
                    const SizedBox(height: _gapAboveTerms),
                    AppCheckboxTile(
                      label: l10n.registrationTermsAgreement,
                      value: state.acceptedTerms,
                      enabled: !state.isSubmitting,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      labelStyle: AppTypography.captionRegular.copyWith(
                        color: colors.textGrey,
                      ),
                      onChanged: (accepted) =>
                          cubit.termsToggled(accepted: accepted),
                    ),
                    const SizedBox(height: _gapBelowTerms),
                    AppButton.filled(
                      label: l10n.registrationSubmit,
                      isLoading: state.isSubmitting,
                      isEnabled: state.canSubmit,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SignInLink(onTap: widget.onSignInRequested),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The banner a failed submission puts at the head of the form.
///
/// Not in the design — the file draws no failure state for this screen — so
/// it is the core's own banner in the error palette rather than a new
/// treatment, and it collapses to nothing when there is no failure.
///
/// It animates its own height so the form does not jump when the banner
/// arrives or leaves.
class _SubmissionFailureBanner extends StatelessWidget {
  const _SubmissionFailureBanner({
    required this.submission,
    required this.onRetry,
    required this.onDismiss,
  });

  final SubmissionState submission;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final failure = submission.failureOrNull;
    final l10n = context.l10n;

    return AnimatedSize(
      duration: AppDurations.medium,
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppDurations.medium,
        switchInCurve: Curves.easeOut,
        child: failure == null || failure.isCancellation
            ? const SizedBox(width: double.infinity)
            : Padding(
                key: ValueKey<String>(
                  '${failure.runtimeType}:${failure.errorCode}',
                ),
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: AppStatusBanner(
                  status: AppStatus.error,
                  title: l10n.registrationSubmitFailedTitle,
                  message: const FailureMessageResolver().resolve(
                    failure,
                    l10n,
                  ),
                  actionLabel: failure.isRetryable ? l10n.actionRetry : null,
                  onActionPressed: failure.isRetryable ? onRetry : null,
                  onDismiss: onDismiss,
                ),
              ),
      ),
    );
  }
}

/// "Already have an account? Sign in", laid out as one centred line.
class _SignInLink extends StatelessWidget {
  const _SignInLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;

    // A `Wrap` rather than a `Row`: the design draws one line and at the
    // shipped sizes it is one line, but a `Row` overflows instead of
    // breaking, and this line is a sentence plus a link in two languages.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xxs,
      children: <Widget>[
        Text(
          l10n.registrationHaveAccount,
          style: AppTypography.labelRegular.copyWith(color: colors.textGrey),
        ),
        Semantics(
          button: true,
          label: l10n.registrationSignIn,
          child: ExcludeSemantics(
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Text(
                l10n.registrationSignIn,
                style: AppTypography.labelSemiBold.copyWith(
                  color: colors.textAccent,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
