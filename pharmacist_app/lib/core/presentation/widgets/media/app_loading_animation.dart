import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../extensions/context_extensions.dart';
import '../../../theme/tokens/tokens.dart';

/// One piece of the loading artwork, placed as a fraction of the scene.
///
/// Fractions rather than pixels, so the scene scales to any size without a
/// second set of numbers to keep in step.
@immutable
class _Sprite {
  const _Sprite(this.asset, this.cx, this.cy, this.fw, this.fh);

  final String asset;

  /// Centre of the piece, 0..1 across the scene.
  final double cx;
  final double cy;

  /// Width and height of the piece, as a fraction of the scene.
  final double fw;
  final double fh;
}

/// The app's branded loading animation: the medicines drop into the basket.
///
/// Built from the design's illustration, cut into its separate pieces. The
/// artwork arrived as a single flat image with no motion in it, so the motion
/// is here rather than in the asset — which also means the timing is ours to
/// tune, and the whole scene costs 133 KB instead of the 1.2 MB the original
/// export weighed.
///
/// Honours `disableAnimations`: a pharmacist who has asked the system to stop
/// motion sees the scene at rest, not a loop. The art still reads as "loading"
/// standing still, so there is nothing to replace it with.
class AppLoadingAnimation extends StatefulWidget {
  const AppLoadingAnimation({this.size = 200, this.semanticLabel, super.key});

  /// Width of the scene. Height follows the artwork's 3:2 proportions.
  final double size;

  /// Defaults to the localised "loading" string.
  final String? semanticLabel;

  @override
  State<AppLoadingAnimation> createState() => _AppLoadingAnimationState();
}

class _AppLoadingAnimationState extends State<AppLoadingAnimation>
    with SingleTickerProviderStateMixin {
  /// The artwork's own proportions, 1536 x 1024.
  static const double _aspectRatio = 1536 / 1024;

  static const String _base = 'assets/animations/loading';

  static const _Sprite _basket = _Sprite(
    '$_base/basket.png',
    0.5098,
    0.7847,
    0.4193,
    0.3730,
  );

  /// The seven medicines, in the order they fall.
  static const List<_Sprite> _items = <_Sprite>[
    _Sprite('$_base/item_1.png', 0.2194, 0.1680, 0.1322, 0.2930),
    _Sprite('$_base/item_3.png', 0.4375, 0.1865, 0.2018, 0.2490),
    _Sprite('$_base/item_2.png', 0.6426, 0.1875, 0.1615, 0.3057),
    _Sprite('$_base/item_4.png', 0.8493, 0.2158, 0.1725, 0.2119),
    _Sprite('$_base/item_5.png', 0.2279, 0.4912, 0.1204, 0.2744),
    _Sprite('$_base/item_7.png', 0.4284, 0.4790, 0.1133, 0.1104),
    _Sprite('$_base/item_6.png', 0.6654, 0.4873, 0.1797, 0.2051),
  ];

  /// Where a medicine disappears: the mouth of the basket, not its centre, so
  /// each one drops *in* rather than sinking through the front panel.
  static const double _mouthX = 0.5098;
  static const double _mouthY = 0.6300;

  late final AnimationController _controller = AnimationController(
    duration: AppDurations.loadingLoop,
    vsync: this,
  );

  bool _isRepeating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncToMotionPreference();
  }

  /// Starts or stops the loop to match the accessibility setting, which can
  /// change while the screen is open.
  void _syncToMotionPreference() {
    final shouldAnimate = !context.disableAnimations;

    if (shouldAnimate && !_isRepeating) {
      _controller.repeat();
      _isRepeating = true;
    } else if (!shouldAnimate && _isRepeating) {
      _controller
        ..stop()
        ..value = 0;
      _isRepeating = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// How far along its fall item [index] is, 0 before it starts and 1 once it
  /// has landed. Staggered so they arrive one after another rather than as a
  /// single clump.
  double _progressFor(int index, double t) {
    const double step = 0.085;
    const double span = 0.45;

    final start = index * step;
    final raw = (t - start) / span;

    return raw.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.size / _aspectRatio;
    final label = widget.semanticLabel ?? context.l10n.actionLoading;

    return Semantics(
      label: label,
      liveRegion: true,
      child: SizedBox(
        width: widget.size,
        height: height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Stack(
            children: <Widget>[
              for (var i = 0; i < _items.length; i++)
                _positioned(
                  _items[i],
                  widget.size,
                  height,
                  _progressFor(i, _controller.value),
                ),
              // Drawn last so a medicine passes behind the basket's front as
              // it lands, which is what sells it as going *into* the basket.
              _positioned(_basket, widget.size, height, 0),
            ],
          ),
        ),
      ),
    );
  }

  /// `lerpDouble` is nullable; this keeps the call sites readable.
  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  Widget _positioned(
    _Sprite sprite,
    double sceneWidth,
    double sceneHeight,
    double progress,
  ) {
    // Eased so a medicine starts slowly, accelerates as it falls, and does not
    // drift at the end.
    final travel = Curves.easeInCubic.transform(progress);

    final x = _lerp(sprite.cx, _mouthX, travel);
    // A small lift before the drop, so it arcs instead of sliding.
    final arc = math.sin(math.pi * travel) * 0.06;
    final y = _lerp(sprite.cy, _mouthY, travel) - arc;

    // Shrinks as it nears the basket, which reads as distance.
    final scale = _lerp(1, 0.45, travel);
    // Fades only at the very end, as it passes the rim.
    final opacity = progress < 0.82
        ? 1.0
        : (1 - (progress - 0.82) / 0.18).clamp(0.0, 1.0);

    final width = sprite.fw * sceneWidth * scale;
    final height = sprite.fh * sceneHeight * scale;

    return Positioned(
      left: x * sceneWidth - width / 2,
      top: y * sceneHeight - height / 2,
      width: width,
      height: height,
      child: Opacity(
        opacity: opacity,
        child: Image.asset(
          sprite.asset,
          fit: BoxFit.contain,
          // Decoded at the size it is drawn, not at the source resolution.
          cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
