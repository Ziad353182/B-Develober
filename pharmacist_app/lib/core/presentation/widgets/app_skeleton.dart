import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';

/// A loading skeleton over a layout that already has the content's shape,
/// painted by skeletonizer with the design-system shimmer tokens.
///
/// The child is the real layout fed placeholder data, so its geometry is the
/// content's geometry and the page does not jump when data lands. Reduced
/// motion swaps the sweep for the static base colour; the skeleton itself is
/// hidden from screen readers behind one loading announcement.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final PaintingEffect effect = context.disableAnimations
        ? SolidColorEffect(color: colors.shimmerBase)
        : ShimmerEffect(
            baseColor: colors.shimmerBase,
            highlightColor: colors.shimmerHighlight,
            duration: AppDurations.shimmer,
          );

    return Semantics(
      label: context.l10n.actionLoading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Skeletonizer(effect: effect, child: child),
      ),
    );
  }
}
