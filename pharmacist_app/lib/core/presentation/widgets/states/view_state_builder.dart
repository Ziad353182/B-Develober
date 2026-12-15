import 'package:material_ui/material_ui.dart';

import '../../../error/failure.dart';
import '../../../error/failure_message_resolver.dart';
import '../../../extensions/context_extensions.dart';
import '../../../theme/tokens/tokens.dart';
import '../../state/view_state.dart';
import '../app_list_tile.dart';
import '../app_message_state.dart';
import '../app_skeleton.dart';

/// Renders a [ViewState], so no screen writes the switch.
///
/// Only [onSuccess] is required. The other four cases have defaults that match
/// the design — a skeleton while loading, the empty state when there is nothing,
/// the error state with a retry when something failed — and a screen overrides
/// only the ones where it genuinely differs. The point is that a screen cannot
/// *forget* a case: the default for "empty" is the empty state, not a blank
/// page that looks like a bug.
///
/// A network failure gets the offline wording rather than the generic error,
/// because "check your connection" tells the pharmacist what to do and
/// "something went wrong" sends them to support.
class ViewStateBuilder<T> extends StatelessWidget {
  const ViewStateBuilder({
    required this.state,
    required this.onSuccess,
    this.onInitial,
    this.onLoading,
    this.onEmpty,
    this.onFailure,
    this.onRetry,
    this.emptyTitle,
    this.emptyMessage,
    this.resolver = const FailureMessageResolver(),
    super.key,
  });

  final ViewState<T> state;

  /// The only required builder: what the screen is actually for.
  final Widget Function(BuildContext context, T data) onSuccess;

  /// Defaults to an empty box: nothing has been requested, so there is nothing
  /// to report. Override for a screen that prompts before it loads.
  final WidgetBuilder? onInitial;

  /// Defaults to a list skeleton.
  final WidgetBuilder? onLoading;

  /// Defaults to [AppMessageState.empty] with [emptyTitle].
  final WidgetBuilder? onEmpty;

  /// Defaults to [AppMessageState.forFailure], which picks the offline or the
  /// error treatment.
  final Widget Function(BuildContext context, Failure failure)? onFailure;

  /// Repeats the request. When absent the failure state shows no retry button
  /// rather than one that does nothing.
  final VoidCallback? onRetry;

  /// Title of the default empty state. Falls back to the generic string, but a
  /// screen should say what is missing: "no orders yet" beats "nothing here".
  final String? emptyTitle;

  final String? emptyMessage;

  final FailureMessageResolver resolver;

  @override
  Widget build(BuildContext context) => state.when(
    initial: () => onInitial?.call(context) ?? const SizedBox.shrink(),
    loading: () =>
        onLoading?.call(context) ??
        AppSkeleton(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            itemCount: 5,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => const AppListTile(
              title: 'رسالة جديدة',
              subtitle: 'وصلتك رسالة جديدة الآن. افتحها لقراءة التفاصيل كاملة والرد عليها في الوقت المتاح.',
              leadingIcon: AppIcons.notification,
              showChevron: true,
            ),
          ),
        ),
    success: (data) => onSuccess(context, data),
    empty: () =>
        onEmpty?.call(context) ??
        AppMessageState.empty(
          title: emptyTitle ?? context.l10n.stateEmptyTitle,
          message: emptyMessage,
        ),
    failure: (failure) =>
        onFailure?.call(context, failure) ??
        AppMessageState.forFailure(
          failure: failure,
          context: context,
          onRetry: onRetry,
          resolver: resolver,
        ),
  );
}
