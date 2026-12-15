import 'package:material_ui/material_ui.dart';

import '../../error/failure.dart';
import '../../error/failure_message_resolver.dart';
import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'app_status_pill.dart';
import 'media/app_icon.dart';

/// Transient confirmations and errors.
///
/// Every helper **removes the snack bar currently on screen before showing the
/// next one**. Flutter queues them by default, so three quick actions produce
/// three snack bars shown in sequence over twelve seconds, the last of which
/// describes something the pharmacist did long ago. Replacing is almost always
/// what was meant.
///
/// A snack bar is for something the user does not have to act on. Anything they
/// must respond to belongs in `AppStatusBanner` or a dialog — a message that
/// disappears after four seconds is a message that can be missed.
abstract final class AppSnackBar {
  static void success(BuildContext context, String message) =>
      _show(context, message: message, status: AppStatus.success);

  static void info(BuildContext context, String message) =>
      _show(context, message: message, status: AppStatus.info);

  static void error(BuildContext context, String message) =>
      _show(context, message: message, status: AppStatus.error);

  /// The offline toast: unlike the four-second confirmations above it stays
  /// until [hide] clears it, because it reports a state, not an event.
  static void offline(BuildContext context, String message) => _show(
    context,
    message: message,
    status: AppStatus.warning,
    icon: AppIcons.offline,
    // No indefinite duration exists; ten years outlives any session, and
    // recovery hides the toast explicitly.
    duration: const Duration(days: 3650),
  );

  /// Clears whatever is on screen, the counterpart [offline] is hidden with
  /// when the connection comes back.
  static void hide(BuildContext context) =>
      ScaffoldMessenger.of(context).removeCurrentSnackBar();

  /// Reports a [Failure], preferring the backend's own message.
  ///
  /// A cancellation is swallowed: the user abandoned the request themselves and
  /// does not need to be told about it.
  static void failure(
    BuildContext context,
    Failure failure, {
    FailureMessageResolver resolver = const FailureMessageResolver(),
    VoidCallback? onRetry,
  }) {
    if (failure.isCancellation) {
      return;
    }
    _show(
      context,
      message: resolver.resolve(failure, context.l10n),
      status: AppStatus.error,
      actionLabel: failure.isRetryable && onRetry != null
          ? context.l10n.actionRetry
          : null,
      onActionPressed: onRetry,
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    required AppStatus status,
    String? actionLabel,
    VoidCallback? onActionPressed,
    AppIconData? icon,
    Duration? duration,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final palette = status.resolve(context);

    messenger
      // See the class comment: replace rather than queue.
      ..removeCurrentSnackBar()
      // The four seconds `AppDurations.snackBar` records, unless the caller
      // asked for a state instead of an event (the offline toast).
      ..showSnackBar(
        SnackBar(
          duration: duration ?? AppDurations.snackBar,
          content: Row(
            children: <Widget>[
              AppIcon(
                icon ?? _iconFor(status),
                size: AppDimensions.iconSm,
                color: palette.base,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodyRegular.copyWith(
                    color: context.appColors.textOnDark,
                  ),
                ),
              ),
            ],
          ),
          action: actionLabel == null || onActionPressed == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  // A primitive the design references directly here: the
                  // action sits on Material's dark snack bar ground, where no
                  // semantic token applies.
                  textColor: AppColors.primary200,
                  onPressed: onActionPressed,
                ),
        ),
      );
  }

  static AppIconData _iconFor(AppStatus status) => switch (status) {
    AppStatus.success => AppIcons.success,
    AppStatus.warning => AppIcons.warning,
    AppStatus.error => AppIcons.error,
    AppStatus.info ||
    AppStatus.prescription ||
    AppStatus.neutral => AppIcons.info,
  };
}
