import 'package:material_ui/material_ui.dart';

import '../../error/failure.dart';
import '../../error/failure_message_resolver.dart';
import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'app_button.dart';
import 'app_status_pill.dart' show AppStatus;
import 'media/app_animated_status_icon.dart';

/// A full-body message: empty, failed, or offline.
///
/// One widget for all three because they share a shape — a glyph, a title, a
/// sentence and at most one action — and because keeping them apart is how an
/// empty list ends up looking like a crash.
///
/// The three factories exist to stop that: [AppMessageState.empty] is not a
/// failure and says so, in neutral grey with no retry button; `error` and
/// `offline` are failures and offer one.
class AppMessageState extends StatelessWidget {
  const AppMessageState({
    required this.icon,
    required this.title,
    this.status = AppStatus.info,
    this.message,
    this.actionLabel,
    this.onActionPressed,
    this.iconColor,
    super.key,
  });

  /// A list that loaded and has nothing in it.
  ///
  /// No retry: the request worked. Offering "try again" here teaches the
  /// pharmacist that the button does nothing, so that when something really
  /// has failed they no longer trust it.
  const AppMessageState.empty({
    required this.title,
    this.message,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  }) : icon = AppIcons.empty,
       iconColor = AppColors.iconLightGrey,
       // Arrives and settles. Nothing failed, so nothing should flinch.
       status = AppStatus.info;

  /// Something failed. [onActionPressed] should repeat the request.
  const AppMessageState.error({
    required this.title,
    this.message,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  }) : icon = AppIcons.error,
       iconColor = AppColors.statusErrorBase,
       // Arrives, then shakes once: the "no" gesture.
       status = AppStatus.error;

  /// The device has no connection.
  ///
  /// Separate from `error` because the wording has to be: "check your
  /// connection" tells the pharmacist what to do, and "something went wrong"
  /// sends them to support for a problem they can fix in two seconds.
  const AppMessageState.offline({
    required this.title,
    this.message,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  }) : icon = AppIcons.offline,
       iconColor = AppColors.iconGrey,
       // Takes one breath, like the other waiting states: a connection that
       // is gone may come back, which is not the same as a failure.
       status = AppStatus.warning;

  /// Builds the right variant for [failure], with the right wording.
  factory AppMessageState.forFailure({
    required Failure failure,
    required BuildContext context,
    VoidCallback? onRetry,
    FailureMessageResolver resolver = const FailureMessageResolver(),
  }) {
    final l10n = context.l10n;
    final message = resolver.resolve(failure, l10n);
    final retryLabel = failure.isRetryable && onRetry != null
        ? l10n.actionRetry
        : null;

    // A connection problem gets the offline treatment, not the generic one.
    if (failure is NetworkFailure) {
      return AppMessageState.offline(
        title: l10n.stateOfflineTitle,
        message: message,
        actionLabel: retryLabel,
        onActionPressed: onRetry,
      );
    }

    return AppMessageState.error(
      title: l10n.stateErrorTitle,
      message: message,
      actionLabel: retryLabel,
      onActionPressed: onRetry,
    );
  }

  final AppIconData icon;

  /// Which motion the glyph makes when the state appears. Set by the named
  /// constructors, because the motion is part of what the state means.
  final AppStatus status;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Center(
      child: SingleChildScrollView(
        // Scrollable so the message is still reachable on a short screen with
        // the keyboard open.
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppAnimatedStatusIcon(
              status: status,
              icon: icon,
              size: AppDimensions.iconXl,
              // The surface keeps its own palette; only the motion comes
              // from the status.
              color: iconColor ?? colors.textLightGrey,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.subtitleLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyRegular.copyWith(
                  color: colors.textGrey,
                ),
              ),
            ],
            if (actionLabel != null && onActionPressed != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              AppButton.outline(
                label: actionLabel!,
                onPressed: onActionPressed,
                size: AppButtonSize.medium,
                leadingIcon: AppIcons.refresh,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
