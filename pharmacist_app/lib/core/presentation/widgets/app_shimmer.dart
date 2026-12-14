import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';
import '../../theme/tokens/tokens.dart';

/// Animates a highlight across its children, for a loading skeleton.
///
/// Written by hand rather than taken from the `shimmer` package: the effect is
/// one gradient and one animation controller, and a dependency for that is a
/// dependency to keep updated for the life of the app.
///
/// It honours `MediaQuery.disableAnimations`. A user who has asked the platform
/// to reduce motion gets the static grey blocks — which still communicate
/// "loading" — rather than a pulse they asked not to see. This matters beyond
/// preference: repetitive motion is a trigger for some vestibular conditions.
class AppShimmer extends StatefulWidget {
  const AppShimmer({required this.child, this.enabled = true, super.key});

  final Widget child;

  /// Set false to freeze the effect without rebuilding the tree, for the moment
  /// real content replaces the skeleton.
  final bool enabled;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.shimmer,
  );

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void didUpdateWidget(AppShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_controller.isAnimating) {
      unawaited(_controller.repeat());
    } else if (!widget.enabled && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    // Reduced motion: the blocks stay, the sweep does not.
    if (context.disableAnimations || !widget.enabled) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          // Follows the reading direction, so the sweep runs the way the eye
          // already moves.
          begin: context.isRtl ? Alignment.centerRight : Alignment.centerLeft,
          end: context.isRtl ? Alignment.centerLeft : Alignment.centerRight,
          colors: <Color>[
            colors.shimmerBase,
            colors.shimmerHighlight,
            colors.shimmerBase,
          ],
          stops: _stopsFor(_controller.value),
        ).createShader(bounds),
        child: child,
      ),
    );
  }

  /// Slides a three-stop gradient across the width.
  ///
  /// The window runs from -0.3 to 1.3 so the highlight enters and leaves
  /// completely instead of appearing in the middle.
  List<double> _stopsFor(double progress) {
    final centre = (progress * 1.6) - 0.3;
    return <double>[
      (centre - 0.3).clamp(0.0, 1.0),
      centre.clamp(0.0, 1.0),
      (centre + 0.3).clamp(0.0, 1.0),
    ];
  }
}

/// One grey block of a skeleton.
///
/// Sized to what it stands in for, so the skeleton has the shape of the content
/// and the page does not jump when the content arrives.
class AppShimmerBox extends StatelessWidget {
  const AppShimmerBox({
    this.height = AppSpacing.md,
    this.width,
    this.borderRadius = AppRadius.allXs,
    super.key,
  }) : _widthFactor = null;

  /// A line of text. [widthFactor] stands in for a line's length, so a
  /// paragraph of skeleton lines does not look like a solid block.
  const AppShimmerBox.line({double this._widthFactor = 1, super.key})
    : height = AppSpacing.sm,
      width = null,
      borderRadius = AppRadius.allXs;

  final double height;
  final double? width;
  final BorderRadius borderRadius;

  final double? _widthFactor;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: context.appColors.shimmerBase,
        borderRadius: borderRadius,
      ),
    );

    return _widthFactor == null
        ? box
        : FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: _widthFactor,
            child: box,
          );
  }
}

/// A skeleton for a list of cards.
///
/// The default for a list that is loading for the first time: it shows how much
/// is coming, which a spinner does not.
class AppListShimmer extends StatelessWidget {
  const AppListShimmer({
    this.itemCount = 5,
    this.itemHeight = 96,
    this.padding = const EdgeInsets.symmetric(vertical: AppSpacing.md),
    super.key,
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => AppShimmer(
    // The skeleton is decoration: the loading state is announced once by the
    // indicator, so a screen reader must not read five grey boxes.
    child: ExcludeSemantics(
      child: ListView.separated(
        padding: padding,
        itemCount: itemCount,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) =>
            AppShimmerBox(height: itemHeight, borderRadius: AppRadius.card),
      ),
    ),
  );
}
