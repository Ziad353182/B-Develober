import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Paints a dashed rounded outline.
///
/// Flutter's `Border` draws solid lines only, and the design's upload box is
/// dashed. Kept to the one shape that needs it rather than added to
/// `AppBorders`, which collects `BorderSide` values the framework can use
/// directly.
class DashedRoundedBorder extends StatelessWidget {
  const DashedRoundedBorder({
    required this.child,
    required this.color,
    required this.radius,
    this.strokeWidth = 1,
    this.dashLength = 6,
    this.gapLength = 4,
    super.key,
  });

  final Widget child;
  final Color color;
  final BorderRadius radius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedBorderPainter(
      color: color,
      radius: radius,
      strokeWidth: strokeWidth,
      dashLength: dashLength,
      gapLength: gapLength,
    ),
    child: child,
  );
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  final Color color;
  final BorderRadius radius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(radius.toRRect(Offset.zero & size).deflate(strokeWidth / 2));

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final step = dashLength + gapLength;

    for (final metric in outline.computeMetrics()) {
      // Shortens the last dash rather than letting it run past the corner it
      // started before, which is what leaves a dash sitting on top of itself.
      for (var start = 0.0; start < metric.length; start += step) {
        final end = math.min(start + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(start, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dashLength != dashLength ||
      oldDelegate.gapLength != gapLength;
}
