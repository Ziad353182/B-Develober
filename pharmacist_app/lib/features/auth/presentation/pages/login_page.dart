import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message_resolver.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/presentation/state/submission_state.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../../../../core/validation/validators.dart';
import '../../data/datasources/login_fields.dart';
import '../../domain/entities/auth_session.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';

/// The pharmacist sign-in screen.
///
/// Deliberately built from the same parts as the registration form: the same
/// `AppTextField`, the same `AppButton`, the same banner, the same vertical
/// rhythm. The two screens are one task seen from two doors, and nothing here
/// styles itself.
class LoginPage extends StatelessWidget {
  const LoginPage({
    required this.onSignedIn,
    required this.onRegisterRequested,
    required this.onForgotPasswordRequested,
    super.key,
  });

  /// Where a recognised account goes. Supplied by the router so the screen
  /// does not have to know which route an account status produces.
  final void Function(AuthSession session) onSignedIn;

  /// Opens the registration form.
  final VoidCallback onRegisterRequested;

  /// Opens password recovery. The approved design has no such screen; the
  /// router decides what to say about that, not this page.
  final VoidCallback onForgotPasswordRequested;

  @override
  Widget build(BuildContext context) => _LoginView(
    onSignedIn: onSignedIn,
    onRegisterRequested: onRegisterRequested,
    onForgotPasswordRequested: onForgotPasswordRequested,
  );
}

class _LoginView extends StatefulWidget {
  const _LoginView({
    required this.onSignedIn,
    required this.onRegisterRequested,
    required this.onForgotPasswordRequested,
  });

  final void Function(AuthSession session) onSignedIn;
  final VoidCallback onRegisterRequested;
  final VoidCallback onForgotPasswordRequested;

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  /// The gap the design leaves between the safe area and the title.
  ///
  /// Measured from the design's own export: the title's ink begins 157.5 from
  /// the top of a frame whose home indicator puts its bottom inset at 34,
  /// which makes the top inset 44 and the title's box 111 below it. 112 is
  /// that, on the scale.
  ///
  /// **It is not the registration form's 88.** The two frames are drawn
  /// differently — this screen carries four controls where the other carries
  /// nine — and each is implemented as drawn.
  static const double _contentTopInset = AppSpacing.xxxxxl + AppSpacing.xxxxl;

  /// Between the password box and the recovery link.
  ///
  /// Measured from the design's own export: the password box ends at 467 and
  /// the link's line box starts at 493.5, which is 26.5 — one step of the
  /// scale away from 24, and the scale wins.
  static const double _gapAboveForgot = AppSpacing.xl;

  /// Between the recovery link and the button.
  ///
  /// Also measured: the button's top edge is 108 below the password box, and
  /// the link's line box takes 20 of that. The link belongs to the field
  /// above it and the button is the screen's own action, so the design gives
  /// the second gap most of the room.
  static const double _gapAboveSubmit = AppSpacing.xxxxxl;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  late final TextEditingController _phone;
  late final TextEditingController _password;

  @override
  void initState() {
    super.initState();
    // Seeded from the cubit, like the registration form: the cubit can
    // outlive this screen, and a pharmacist who was sent to a result screen
    // and came back must find what they typed.
    final state = context.read<LoginCubit>().state;
    _phone = TextEditingController(text: state.emailOrPhone);
    _password = TextEditingController(text: state.password);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    context.dismissKeyboard();
    context.read<LoginCubit>().submit(
      isFormValid: _formKey.currentState?.validate() ?? false,
    );
  }

  /// Brings the failure banner into view. A message at the top of a form the
  /// pharmacist has scrolled past is a message nobody reads.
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

  void _onSubmissionChanged(BuildContext context, LoginState state) {
    final outcome = state.outcome;

    if (state.submission.isSucceeded && outcome != null) {
      // Put the form back to rest first: coming back to this screen must not
      // navigate away from it again.
      context.read<LoginCubit>().acknowledgeSubmission();
      widget.onSignedIn(outcome);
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

    return BlocConsumer<LoginCubit, LoginState>(
      listenWhen: (previous, current) =>
          previous.submission != current.submission,
      listener: _onSubmissionChanged,
      builder: (context, state) {
        final cubit = context.read<LoginCubit>();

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
                      l10n.loginTitle,
                      // 24 bold, not the registration form's 18 semibold.
                      // The export settles it: the same sentence measures
                      // 219.5 wide and 31 tall there against 162 and 23 at
                      // 18, which is the 24/18 ratio and nothing else.
                      style: AppTypography.pageTitle.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.loginSubtitle,
                      style: AppTypography.labelRegular.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxxxl),
                    _SignInFailureBanner(
                      submission: state.submission,
                      onRetry: _submit,
                      onDismiss: cubit.dismissFailure,
                    ),
                    AppTextField(
                      label: l10n.loginPhoneLabel,
                      hint: l10n.loginPhoneHint,
                      controller: _phone,
                      onChanged: cubit.emailOrPhoneChanged,
                      validator: validators.emailOrPhone,
                      errorText: state.fieldErrors[LoginFields.emailOrPhone],
                      // One field for two kinds of value, because that is
                      // what `LoginRequestDto.EmailOrPhone` is. The email
                      // keyboard rather than the phone pad: the phone pad
                      // cannot type an address at all, while the email
                      // keyboard types digits fine.
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      // No digits-only formatter for the same reason.
                      autocorrect: false,
                      enableSuggestions: false,
                      // Read left to right in Arabic too.
                      forceLtr: true,
                      enabled: !state.isSubmitting,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPasswordField(
                      label: l10n.loginPasswordLabel,
                      hint: l10n.loginPasswordHint,
                      controller: _password,
                      onChanged: cubit.passwordChanged,
                      // The contract's own rule, not a guess: section 11
                      // gives `LoginRequestDto.Password` a
                      // `MinimumLength = 8`, so a shorter one is a 400 the
                      // app can save the pharmacist from waiting for.
                      validator: validators.password,
                      errorText: state.fieldErrors[LoginFields.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      enabled: !state.isSubmitting,
                    ),
                    const SizedBox(height: _gapAboveForgot),
                    _ForgotPasswordLink(
                      onTap: widget.onForgotPasswordRequested,
                      enabled: !state.isSubmitting,
                    ),
                    const SizedBox(height: _gapAboveSubmit),
                    AppButton.filled(
                      label: l10n.loginSubmit,
                      isLoading: state.isSubmitting,
                      isEnabled: state.canSubmit,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _RegisterLink(
                      onTap: widget.onRegisterRequested,
                      enabled: !state.isSubmitting,
                    ),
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

/// The banner a failed sign-in puts at the head of the form.
///
/// The same component, wording pattern and behaviour as the registration
/// form's: the backend's own sentence when it sent one, a retry only when
/// retrying could help, and a collapsing height so the form does not jump.
class _SignInFailureBanner extends StatelessWidget {
  const _SignInFailureBanner({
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
                  title: l10n.loginFailedTitle,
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

/// "Forgot your password?", at the end of the line under the password field.
class _ForgotPasswordLink extends StatelessWidget {
  const _ForgotPasswordLink({required this.onTap, required this.enabled});

  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;

    return Align(
      // Directional, so it sits under the end of the field in both
      // languages rather than jumping to the wrong side in English.
      alignment: AlignmentDirectional.centerEnd,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: l10n.loginForgotPassword,
        child: ExcludeSemantics(
          child: GestureDetector(
            onTap: enabled ? onTap : null,
            behavior: HitTestBehavior.opaque,
            child: Text(
              l10n.loginForgotPassword,
              style: AppTypography.captionSemiBold.copyWith(
                color: enabled ? colors.textAccent : colors.textDisabled,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Don't have an account? Register your pharmacy", as one centred line.
///
/// The mirror of the registration form's sign-in link, built the same way: a
/// `Wrap` rather than a `Row`, because a `Row` overflows instead of breaking
/// and this line is a sentence plus a link in two languages.
class _RegisterLink extends StatelessWidget {
  const _RegisterLink({required this.onTap, required this.enabled});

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
          l10n.loginNoAccount,
          style: AppTypography.labelRegular.copyWith(color: colors.textGrey),
        ),
        Semantics(
          button: true,
          enabled: enabled,
          label: l10n.loginRegisterPharmacy,
          child: ExcludeSemantics(
            child: GestureDetector(
              onTap: enabled ? onTap : null,
              behavior: HitTestBehavior.opaque,
              child: Text(
                l10n.loginRegisterPharmacy,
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
