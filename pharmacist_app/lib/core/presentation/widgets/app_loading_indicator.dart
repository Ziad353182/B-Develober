import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';

/// The app's progress indicator.
///
/// Carries an accessibility label, because a spinner with none is silence to a
/// screen reader: the user is told nothing is happening while the app waits.
///
/// Prefer a skeleton (`AppShimmer`) for content that is about to arrive in a
/// known shape, and keep this for an action whose duration is unknown.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    this.size = AppDimensions.iconLg,
    this.color,
    super.key,
  });

  /// Fills the space it is given and centres itself, for a page body.
  const AppLoadingIndicator.page({super.key})
    : size = AppDimensions.iconLg,
      color = null;

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.actionLoading,
    liveRegion: true,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: SizedBox(
          height: size,
          width: size,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? context.appColors.actionPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}
