import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';
import 'app_button.dart';

/// What the user did with a confirmation dialog.
///
/// Three outcomes, not a `bool?`. "Cancelled" and "dismissed by tapping
/// outside" look identical as `null`, and they are not the same event: one is a
/// decision and the other is a slip, and a screen that logs or re-prompts
/// should be able to tell them apart.
enum AppDialogResult {
  /// The confirming action was tapped.
  confirmed,

  /// The cancel button was tapped.
  cancelled,

  /// The dialog was dismissed without a choice — the barrier or the back
  /// gesture.
  dismissed;

  bool get isConfirmed => this == AppDialogResult.confirmed;
}

/// The app's dialogs.
///
/// Static helpers rather than widgets, because a dialog is something a screen
/// *does* and the call site reads better as one line than as a `showDialog`
/// with a builder.
abstract final class AppDialog {
  /// Asks the user to confirm, and reports what they chose.
  ///
  /// [isDestructive] renders the confirming button in the danger variant. Set
  /// it for anything irreversible — cancelling an order, deleting an account —
  /// so the dangerous choice is never the inviting one.
  static Future<AppDialogResult> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    bool isDestructive = false,
    bool barrierDismissible = true,
  }) async {
    final l10n = context.l10n;

    final result = await showDialog<AppDialogResult>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => _DialogFrame(
        title: title,
        message: message,
        actions: <Widget>[
          Expanded(
            child: AppButton.outline(
              label: cancelLabel ?? l10n.actionCancel,
              size: AppButtonSize.medium,
              onPressed: () =>
                  Navigator.of(dialogContext).pop(AppDialogResult.cancelled),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: isDestructive
                ? AppButton.danger(
                    label: confirmLabel ?? l10n.actionConfirm,
                    size: AppButtonSize.medium,
                    onPressed: () =>
                        Navigator.of(dialogContext)
                            .pop(AppDialogResult.confirmed),
                  )
                : AppButton.filled(
                    label: confirmLabel ?? l10n.actionConfirm,
                    size: AppButtonSize.medium,
                    onPressed: () =>
                        Navigator.of(dialogContext)
                            .pop(AppDialogResult.confirmed),
                  ),
          ),
        ],
      ),
    );

    // `null` means the barrier or the back gesture, which is its own outcome.
    return result ?? AppDialogResult.dismissed;
  }

  /// States something and waits for an acknowledgement.
  static Future<void> inform(
    BuildContext context, {
    required String title,
    required String message,
    String? actionLabel,
    bool barrierDismissible = true,
  }) {
    final l10n = context.l10n;

    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => _DialogFrame(
        title: title,
        message: message,
        actions: <Widget>[
          Expanded(
            child: AppButton.filled(
              label: actionLabel ?? l10n.actionOk,
              size: AppButtonSize.medium,
              onPressed: Navigator.of(dialogContext).pop,
            ),
          ),
        ],
      ),
    );
  }

  /// Shows a blocking spinner while [action] runs, and returns its result.
  ///
  /// The dialog is closed in a `finally`, so a thrown action does not leave the
  /// pharmacist looking at a spinner they cannot dismiss — which is the failure
  /// mode of every hand-rolled version of this, and the reason it is here once
  /// instead of in each screen.
  ///
  /// Reach for it only where the user genuinely must not touch anything until
  /// the action completes. For most requests a button's own loading state is
  /// better: it does not take the screen away.
  static Future<T> whileBusy<T>(
    BuildContext context,
    Future<T> Function() action,
  ) async {
    final navigator = Navigator.of(context, rootNavigator: true);

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        // The back gesture must not close it either: the action is still
        // running and the screen behind is not ready for input.
        builder: (dialogContext) => const PopScope(
          canPop: false,
          child: Center(
            child: SizedBox(
              height: AppDimensions.iconLg,
              width: AppDimensions.iconLg,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                // Painted on `AppColors.scrim`, which is a fixed token, so the
                // spinner stays the on-dark tone whatever the palette does.
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.textOnDark),
              ),
            ),
          ),
        ),
      ),
    );

    try {
      return await action();
    } finally {
      if (navigator.canPop()) {
        navigator.pop();
      }
    }
  }
}

/// The shared frame: title, message, and a row of actions.
class _DialogFrame extends StatelessWidget {
  const _DialogFrame({
    required this.title,
    required this.message,
    required this.actions,
  });

  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: AppTypography.subtitleLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              style: AppTypography.bodyRegular.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(children: actions),
          ],
        ),
      ),
    );
  }
}
