import 'package:flutter/widgets.dart';

class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({
    required this.color,
    required this.width,
    required this.radius,
  });

  final Color color;
  final double width;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(width / 2),
      Radius.circular(radius - width / 2),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final dash = width * 3;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      final count = (metric.length / (dash * 2)).floor().clamp(1, 100000);
      final step = metric.length / count;
      for (var d = 0.0; d < metric.length; d += step) {
        canvas.drawPath(metric.extractPath(d, d + step / 2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color || old.width != width || old.radius != radius;
}
