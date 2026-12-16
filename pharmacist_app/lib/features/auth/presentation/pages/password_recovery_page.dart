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
import '../../data/datasources/login_fields.dart';
import '../cubit/password_recovery_cubit.dart';
import '../cubit/password_recovery_state.dart';

/// Password recovery, step one: ask for the number the account is under.
///
/// **Not in the approved design.** There is no recovery screen in the Figma
/// file, so this one is assembled from the parts the sign-in screen already
/// uses — the same field, button, banner, type scale and rhythm — rather than
/// drawn fresh. Its top inset, title size and gaps are the sign-in screen's,
/// so the two read as one pair when the link moves between them.
///
/// ### Why there is only one step
///
/// What recovery actually does is undecided. `INTEGRATIONS.md` records
/// "SMS or OTP — Unknown — Not confirmed" as of 2026-12-15, and
/// `API_CONTRACTS.md` records that no backend contract has been delivered. A
/// code entry screen, a new-password screen, a confirmation field — each of
/// those is a different mechanism, and building one would be choosing the
/// mechanism in Flutter.
///
/// So the screen does the part that is known: a pharmacist signs in with a
/// phone number, so recovery starts from a phone number, and the request
/// either reached the platform or it did not. The confirmation deliberately
/// claims nothing about what happens next — see `authRecoverySentMessage` in
/// the ARB files, which is the one string to rewrite when the mechanism is
/// settled.
class PasswordRecoveryPage extends StatelessWidget {
  const PasswordRecoveryPage({required this.onBackToSignIn, super.key});

  /// Returns to sign-in. Supplied by the router.
  final VoidCallback onBackToSignIn;

  @override
  Widget build(BuildContext context) =>
      _PasswordRecoveryView(onBackToSignIn: onBackToSignIn);
}

class _PasswordRecoveryView extends StatefulWidget {
  const _PasswordRecoveryView({required this.onBackToSignIn});

  final VoidCallback onBackToSignIn;

  @override
  State<_PasswordRecoveryView> createState() => _PasswordRecoveryViewState();
}

class _PasswordRecoveryViewState extends State<_PasswordRecoveryView> {
  /// The sign-in screen's own inset, so moving between the two does not shift
  /// the heading.
  static const double _contentTopInset = AppSpacing.xxxxxl + AppSpacing.xxxxl;

  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController(
      text: context.read<PasswordRecoveryCubit>().state.phone,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    context.dismissKeyboard();
    context.read<PasswordRecoveryCubit>().submit(
      isFormValid: _formKey.currentState?.validate() ?? false,
    );
  }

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final validators = Validators(l10n);

    return BlocConsumer<PasswordRecoveryCubit, PasswordRecoveryState>(
      listenWhen: (previous, current) =>
          previous.submission != current.submission,
      listener: (context, state) {
        if (state.submission.isFailed) {
          _scrollToTop();
        }
      },
      builder: (context, state) {
        final cubit = context.read<PasswordRecoveryCubit>();

        return AppScaffold(
          // Unlike sign-in, this screen has somewhere to go back to.
          onBack: widget.onBackToSignIn,
          body: AppKeyboardDismisser(
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              // One switch for the whole body: the form leaves and the
              // confirmation arrives as one movement, rather than the form
              // collapsing and a panel appearing in its place.
              child: AnimatedSize(
                duration: AppDurations.slow,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: AppDurations.slow,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeIn,
                  child: state.isRequestAccepted
                      ? _RequestAccepted(
                          key: const ValueKey<String>('accepted'),
                          phone: state.trimmedPhone,
                          onBackToSignIn: widget.onBackToSignIn,
                        )
                      : Form(
                          key: _formKey,
                          autovalidateMode: state.hasAttemptedSubmit
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          child: Column(
                            key: const ValueKey<String>('form'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              const SizedBox(height: _contentTopInset),
                              Text(
                                l10n.authRecoveryTitle,
                                style: AppTypography.pageTitle.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                l10n.authRecoverySubtitle,
                                style: AppTypography.labelRegular.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxxxl),
                              _RecoveryFailureBanner(
                                submission: state.submission,
                                onRetry: _submit,
                                onDismiss: cubit.dismissFailure,
                              ),
                              AppTextField(
                                label: l10n.loginPhoneLabel,
                                hint: l10n.loginPhoneHint,
                                controller: _phone,
                                onChanged: cubit.phoneChanged,
                                validator: validators.phone,
                                errorText:
                                    state.fieldErrors[LoginFields.emailOrPhone],
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.done,
                                inputFormatters: AppInputFormatters.phone,
                                forceLtr: true,
                                onSubmitted: (_) => _submit(),
                                enabled: !state.isSubmitting,
                              ),
                              const SizedBox(height: AppSpacing.xxxxxl),
                              AppButton.filled(
                                label: l10n.authRecoverySubmit,
                                isLoading: state.isSubmitting,
                                isEnabled: state.canSubmit,
                                onPressed: _submit,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _BackToSignInLink(
                                onTap: widget.onBackToSignIn,
                                enabled: !state.isSubmitting,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// What the screen becomes once the platform has taken the request.
///
/// It uses the same result composition as every other outcome in the module,
/// so a pharmacist who has seen the registration result screens recognises
/// this one. The message says the request was received and nothing more: no
/// code, no link, no inbox, because none of those is confirmed.
class _RequestAccepted extends StatelessWidget {
  const _RequestAccepted({
    required this.phone,
    required this.onBackToSignIn,
    super.key,
  });

  final String phone;
  final VoidCallback onBackToSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxxxl,
        bottom: AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppResultView(
            illustration: AppResultIllustration.requestReceived(
              l10n.authRecoverySentIllustration,
            ),
            pillLabel: l10n.authRecoverySentPill,
            status: AppStatus.success,
            title: l10n.authRecoverySentTitle,
            message: l10n.authRecoverySentMessage(phone),
          ),
          const SizedBox(height: AppSpacing.xxl),
          AppButton.filled(
            label: l10n.authRecoveryBackToSignIn,
            onPressed: onBackToSignIn,
          ),
        ],
      ),
    );
  }
}

/// The same banner the sign-in form uses, for the same reasons.
class _RecoveryFailureBanner extends StatelessWidget {
  const _RecoveryFailureBanner({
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
                  title: l10n.authRecoveryFailedTitle,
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

/// "Remembered it? Sign in", the mirror of the sign-in screen's register line.
class _BackToSignInLink extends StatelessWidget {
  const _BackToSignInLink({required this.onTap, required this.enabled});

  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xxs,
      children: <Widget>[
        Text(
          l10n.authRecoveryRemembered,
          style: AppTypography.labelRegular.copyWith(color: colors.textGrey),
        ),
        Semantics(
          button: true,
          enabled: enabled,
          label: l10n.authRecoveryBackToSignIn,
          child: ExcludeSemantics(
            child: GestureDetector(
              onTap: enabled ? onTap : null,
              behavior: HitTestBehavior.opaque,
              child: Text(
                l10n.authRecoveryBackToSignIn,
                style: AppTypography.labelSemiBold.copyWith(
                  color: enabled ? colors.textAccent : colors.textDisabled,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
