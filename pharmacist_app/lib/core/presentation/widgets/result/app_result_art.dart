import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../extensions/context_extensions.dart';
import '../app_status_pill.dart';

/// The glyph a result badge draws, and how it is stroked.
enum AppResultGlyph {
  /// A tick, drawn left to right. Confirmation.
  check,

  /// A cross, drawn one stroke after the other. Something did not happen.
  cross,

  /// A clock face with hands that sweep. Received, not yet decided.
  clock,
}

/// A result illustration: the designer's artwork, with the motion driven by
/// Flutter instead of baked into an animated file.
///
/// **Why not a GIF.** The artwork used to arrive as an 8 frame GIF on a 240 ms
/// cadence — about four frames a second, which stutters visibly, and roughly
/// 160 to 255 KB an asset. Driving the same idea from a still costs a fraction
/// of that, runs at the display's own rate, and can do three things a GIF
/// cannot: play **once** when the result arrives rather than looping forever,
/// stop for a pharmacist who has asked the system to reduce motion, and take
/// its colour from the status so one widget serves success, failure and
/// pending alike.
///
/// A looping success animation is also the wrong idea. A confirmation should
/// resolve and settle; something that keeps replaying reads as "still working"
/// and pulls the eye away from the message underneath it.
///
/// The timeline, once:
///
/// | from | to | what |
/// |---|---|---|
/// | 0 | 500 ms | the scene fades up and settles from 92 % |
/// | 350 | 800 ms | the badge arrives, slightly overshooting |
/// | 550 | 1150 ms | the glyph strokes itself in |
/// | 600 | 1400 ms | one ring expands out of the badge and fades |
///
/// After that a four second float keeps the scene from looking frozen, at an
/// amplitude low enough (±3 logical pixels) that it reads as depth rather than
/// movement.
class AppResultArt extends StatefulWidget {
  const AppResultArt({
    required this.assetPath,
    required this.status,
    required this.glyph,
    required this.width,
    required this.height,
    required this.semanticLabel,
    super.key,
  });

  final String assetPath;
  final AppStatus status;
  final AppResultGlyph glyph;
  final double width;
  final double height;
  final String semanticLabel;

  /// The badge's diameter, as a share of the artwork's shorter side. Keeps the
  /// badge in proportion whatever size the scene is drawn at.
  static const double badgeScale = 0.34;

  @override
  State<AppResultArt> createState() => _AppResultArtState();
}

class _AppResultArtState extends State<AppResultArt>
    with TickerProviderStateMixin {
  late final AnimationController _arrival = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void initState() {
    super.initState();
    // Started here rather than in the field initialiser: a pharmacist who has
    // asked for reduced motion gets the finished state and no controller
    // running behind it.
    if (!_prefersReducedMotion) {
      _arrival.forward();
      _float.repeat(reverse: true);
    }
  }

  /// Read from the window rather than the context, because [initState] runs
  /// before `dependOnInheritedWidgetOfExactType` is allowed.
  bool get _prefersReducedMotion => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  @override
  void didUpdateWidget(AppResultArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only a change of meaning replays the arrival. A rebuild for any other
    // reason — a locale change, a parent setState — leaves it settled.
    if (oldWidget.status != widget.status ||
        oldWidget.glyph != widget.glyph ||
        oldWidget.assetPath != widget.assetPath) {
      if (!context.disableAnimations) {
        _arrival.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _arrival.dispose();
    _float.dispose();
    super.dispose();
  }

  static double _segment(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final still = context.disableAnimations;
    final base = widget.width < widget.height ? widget.width : widget.height;
    final badgeSize = base * AppResultArt.badgeScale;
    final color = widget.status.resolve(context).base;

    if (still) {
      // Everything at its end state, nothing running.
      return _frame(
        badgeSize: badgeSize,
        color: color,
        sceneOpacity: 1,
        sceneScale: 1,
        badgeScale: 1,
        glyphProgress: 1,
        ringProgress: 1,
        floatOffset: 0,
      );
    }

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_arrival, _float]),
      builder: (context, _) {
        final t = _arrival.value;
        return _frame(
          badgeSize: badgeSize,
          color: color,
          sceneOpacity: Curves.easeOut.transform(_segment(t, 0, 0.36)),
          sceneScale:
              0.92 + 0.08 * Curves.easeOutCubic.transform(_segment(t, 0, 0.36)),
          badgeScale: Curves.easeOutBack.transform(_segment(t, 0.25, 0.57)),
          glyphProgress: Curves.easeOutCubic.transform(_segment(t, 0.39, 0.82)),
          ringProgress: _segment(t, 0.43, 1),
          // A full cycle of the float controller is one rise and fall.
          floatOffset:
              -3 *
              math.sin(_float.value * math.pi) *
              Curves.easeInOut.transform(_segment(t, 0.5, 1)),
        );
      },
    );
  }

  Widget _frame({
    required double badgeSize,
    required Color color,
    required double sceneOpacity,
    required double sceneScale,
    required double badgeScale,
    required double glyphProgress,
    required double ringProgress,
    required double floatOffset,
  }) {
    return Semantics(
      label: widget.semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: Transform.translate(
          offset: Offset(0, floatOffset),
          child: SizedBox(
            width: widget.width,
            // The badge overhangs the artwork, so the box is taller than the
            // scene by the part that sticks out.
            height: widget.height + badgeSize * 0.18,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Opacity(
                    opacity: sceneOpacity,
                    child: Transform.scale(
                      scale: sceneScale,
                      child: Image.asset(
                        widget.assetPath,
                        width: widget.width,
                        height: widget.height,
                        fit: BoxFit.contain,
                        // Decoded at the size it is drawn at, not at the
                        // asset's own, which keeps a 634 px scene from
                        // sitting in memory at full resolution.
                        cacheWidth:
                            (widget.width *
                                    MediaQuery.devicePixelRatioOf(context))
                                .round(),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: widget.width * 0.02,
                  bottom: 0,
                  child: Transform.scale(
                    scale: badgeScale,
                    child: SizedBox.square(
                      dimension: badgeSize,
                      child: CustomPaint(
                        painter: _BadgePainter(
                          color: color,
                          surface: context.appColors.surfaceWhite,
                          glyph: widget.glyph,
                          glyphProgress: glyphProgress,
                          ringProgress: ringProgress,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the badge: a ring pulsing out of a filled disc, and the glyph.
class _BadgePainter extends CustomPainter {
  const _BadgePainter({
    required this.color,
    required this.surface,
    required this.glyph,
    required this.glyphProgress,
    required this.ringProgress,
  });

  final Color color;
  final Color surface;
  final AppResultGlyph glyph;
  final double glyphProgress;
  final double ringProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    // The disc leaves room for the collar, so a badge over busy artwork still
    // reads as one object rather than a hole in the scene.
    final collar = size.width * 0.06;
    final radius = size.width / 2 - collar;

    if (ringProgress > 0 && ringProgress < 1) {
      canvas.drawCircle(
        centre,
        radius + (size.width * 0.34) * Curves.easeOut.transform(ringProgress),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.045
          ..color = color.withValues(alpha: 0.38 * (1 - ringProgress)),
      );
    }

    canvas
      ..drawCircle(centre, radius + collar, Paint()..color = surface)
      ..drawCircle(centre, radius, Paint()..color = color);

    if (glyphProgress <= 0) {
      return;
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = surface;

    for (final path in _paths(size, centre, radius)) {
      canvas.drawPath(_partial(path, glyphProgress), stroke);
    }
  }

  /// The glyph as one or more paths, in draw order.
  List<Path> _paths(Size size, Offset c, double r) {
    switch (glyph) {
      case AppResultGlyph.check:
        return <Path>[
          Path()
            ..moveTo(c.dx - r * 0.46, c.dy + r * 0.02)
            ..lineTo(c.dx - r * 0.12, c.dy + r * 0.36)
            ..lineTo(c.dx + r * 0.48, c.dy - r * 0.34),
        ];
      case AppResultGlyph.cross:
        final a = r * 0.38;
        return <Path>[
          Path()
            ..moveTo(c.dx - a, c.dy - a)
            ..lineTo(c.dx + a, c.dy + a),
          Path()
            ..moveTo(c.dx + a, c.dy - a)
            ..lineTo(c.dx - a, c.dy + a),
        ];
      case AppResultGlyph.clock:
        return <Path>[
          // The face, opened at the top so the stroke starts where a dial
          // would, then the two hands.
          Path()..addArc(
            Rect.fromCircle(center: c, radius: r * 0.52),
            -math.pi / 2,
            math.pi * 2,
          ),
          Path()
            ..moveTo(c.dx, c.dy)
            ..lineTo(c.dx, c.dy - r * 0.34),
          Path()
            ..moveTo(c.dx, c.dy)
            ..lineTo(c.dx + r * 0.26, c.dy + r * 0.1),
        ];
    }
  }

  /// The first [t] of a path, so a stroke appears to be drawn rather than to
  /// appear. Several paths share one [t]: each is drawn to the same fraction
  /// of its own length, which keeps a two stroke glyph in step.
  static Path _partial(Path path, double t) {
    if (t >= 1) {
      return path;
    }
    final drawn = Path();
    for (final ui.PathMetric metric in path.computeMetrics()) {
      drawn.addPath(metric.extractPath(0, metric.length * t), Offset.zero);
    }
    return drawn;
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.glyphProgress != glyphProgress ||
      old.ringProgress != ringProgress ||
      old.color != color ||
      old.glyph != glyph ||
      old.surface != surface;
}
