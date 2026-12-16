import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../extensions/context_extensions.dart';
import '../../../theme/app_status_colors.dart';
import '../../../theme/tokens/tokens.dart';
import '../app_status_pill.dart';
import 'app_icon.dart';

/// A status glyph that arrives rather than appears.
///
/// Every icon-based piece of feedback in the authentication flow draws its
/// symbol through this widget, so the four statuses move the same way
/// wherever they are shown: a banner at the head of a form and a full result
/// screen use one vocabulary of motion.
///
/// Each status gets the motion its meaning asks for, not a single shared
/// animation applied four times:
///
/// * **success** lands with a small overshoot and a ring that opens and fades
///   behind it. The only state that is allowed to feel like celebration.
/// * **error** arrives at rest and then sways once, left and right. A refusal
///   that bounced in would be read as cheerful; a sway is the gesture for
///   "no" and it stops.
/// * **warning** arrives and breathes once, which is what waiting looks like.
/// * **info** and **neutral** fade and rise. No character of their own.
///
/// The animation runs **once, when the icon arrives or when its status
/// changes** — not on every rebuild. A banner that re-animates whenever the
/// form behind it rebuilds is the most common way this kind of widget goes
/// wrong.
///
/// Honours the platform's reduce-motion setting by rendering the finished
/// state immediately.
class AppAnimatedStatusIcon extends StatefulWidget {
  const AppAnimatedStatusIcon({
    required this.status,
    this.icon,
    this.size = AppDimensions.iconSm,
    this.showBackground = false,
    this.semanticLabel,
    this.color,
    super.key,
  });

  final AppStatus status;

  /// Overrides the glyph the status would pick.
  final AppIconData? icon;

  /// The glyph's own size. The circle behind it, when there is one, is sized
  /// from this.
  final double size;

  /// Draws the status's tinted circle behind the glyph. A result screen wants
  /// it; a glyph already inside a tinted banner does not.
  final bool showBackground;

  final String? semanticLabel;

  /// Overrides the glyph's colour, leaving the motion and the circle behind
  /// it to [status].
  ///
  /// For a surface whose palette is not the status palette — an empty list
  /// draws its glyph grey because nothing has gone wrong, while still wanting
  /// the arrive-and-settle motion that `info` carries.
  final Color? color;

  /// How much larger the circle is than the glyph it holds.
  static const double backgroundScale = 2.2;

  @override
  State<AppAnimatedStatusIcon> createState() => _AppAnimatedStatusIconState();
}

class _AppAnimatedStatusIconState extends State<AppAnimatedStatusIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow + AppDurations.medium,
  )..forward();

  @override
  void didUpdateWidget(AppAnimatedStatusIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only a change of meaning restarts the motion. A rebuild for any other
    // reason leaves the icon where it settled.
    if (oldWidget.status != widget.status || oldWidget.icon != widget.icon) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.status.resolve(context);
    final glyph = AppIcon(
      widget.icon ?? _iconFor(widget.status),
      size: widget.size,
      color: widget.color ?? palette.base,
      semanticLabel: widget.semanticLabel,
    );

    if (context.disableAnimations) {
      return _framed(palette, glyph, ringProgress: 1, opacity: 1);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final motion = _StatusMotion.of(widget.status, t);

        return Opacity(
          opacity: motion.opacity,
          child: Transform.translate(
            offset: Offset(motion.dx * widget.size, motion.dy * widget.size),
            child: Transform.scale(
              scale: motion.scale,
              child: _framed(
                palette,
                child!,
                ringProgress: motion.ring,
                opacity: motion.opacity,
              ),
            ),
          ),
        );
      },
      child: glyph,
    );
  }

  Widget _framed(
    StatusPalette palette,
    Widget glyph, {
    required double ringProgress,
    required double opacity,
  }) {
    if (!widget.showBackground) {
      return glyph;
    }

    final diameter = widget.size * AppAnimatedStatusIcon.backgroundScale;

    return SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: <Widget>[
          // The ring only exists while it is opening; once it has faded there
          // is nothing left to paint.
          if (ringProgress > 0 && ringProgress < 1)
            Transform.scale(
              scale: 1 + (0.35 * ringProgress),
              child: Opacity(
                opacity: (1 - ringProgress) * 0.6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: palette.base,
                      width: AppDimensions.emphasisBorderWidth,
                    ),
                  ),
                  child: SizedBox(width: diameter, height: diameter),
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.background,
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: diameter,
              height: diameter,
              child: Center(child: glyph),
            ),
          ),
        ],
      ),
    );
  }

  static AppIconData _iconFor(AppStatus status) => switch (status) {
    AppStatus.success => AppIcons.success,
    AppStatus.warning => AppIcons.warning,
    AppStatus.error => AppIcons.error,
    AppStatus.info => AppIcons.info,
    AppStatus.prescription => AppIcons.prescription,
    AppStatus.neutral => AppIcons.info,
  };
}

/// The transform a status asks for at a point in its animation.
@immutable
class _StatusMotion {
  const _StatusMotion({
    required this.scale,
    required this.opacity,
    this.dx = 0,
    this.dy = 0,
    this.ring = 0,
  });

  factory _StatusMotion.of(AppStatus status, double t) => switch (status) {
    AppStatus.success => _success(t),
    AppStatus.error => _error(t),
    AppStatus.warning => _warning(t),
    AppStatus.info ||
    AppStatus.prescription ||
    AppStatus.neutral => _neutral(t),
  };

  final double scale;
  final double opacity;

  /// Offsets in multiples of the glyph's own size, so the gesture is the same
  /// shape whatever size the icon is drawn at.
  final double dx;
  final double dy;

  /// How far the success ring has opened, 0 to 1. Zero means no ring.
  final double ring;

  /// Arrives small, overshoots slightly, settles; a ring opens behind it.
  static _StatusMotion _success(double t) {
    final arrive = _interval(t, 0, 0.55);
    return _StatusMotion(
      scale: 0.6 + (0.4 * Curves.easeOutBack.transform(arrive)),
      opacity: Curves.easeOut.transform(_interval(t, 0, 0.3)),
      ring: Curves.easeOut.transform(_interval(t, 0.25, 0.9)),
    );
  }

  /// Arrives at rest, then sways once left and right and stops.
  ///
  /// Two beats, not a shake: a refusal should read as deliberate. The
  /// amplitude is a twelfth of the glyph, which is visible without being a
  /// judder.
  static _StatusMotion _error(double t) {
    final arrive = _interval(t, 0, 0.45);
    final sway = _interval(t, 0.45, 1);
    return _StatusMotion(
      scale: 0.88 + (0.12 * Curves.easeOutCubic.transform(arrive)),
      opacity: Curves.easeOut.transform(_interval(t, 0, 0.3)),
      // One full period, damped to nothing by the end.
      dx: math.sin(sway * 2 * math.pi) * (1 - sway) / 12,
    );
  }

  /// Arrives, then takes one slow breath: the shape of waiting.
  static _StatusMotion _warning(double t) {
    final arrive = _interval(t, 0, 0.45);
    final breath = _interval(t, 0.45, 1);
    return _StatusMotion(
      scale:
          (0.85 + (0.15 * Curves.easeOutCubic.transform(arrive))) +
          (math.sin(breath * math.pi) * 0.06),
      opacity: Curves.easeOut.transform(_interval(t, 0, 0.3)),
    );
  }

  /// Fades and rises. No character of its own.
  static _StatusMotion _neutral(double t) {
    final arrive = Curves.easeOutCubic.transform(_interval(t, 0, 0.6));
    return _StatusMotion(
      scale: 1,
      opacity: Curves.easeOut.transform(_interval(t, 0, 0.4)),
      dy: 0.25 * (1 - arrive),
    );
  }

  /// [t] rescaled so that [start] is 0 and [end] is 1, clamped at both ends.
  static double _interval(double t, double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);
}
