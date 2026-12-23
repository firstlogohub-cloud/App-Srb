import 'dart:math' as math;

import 'package:flutter/rendering.dart';

class CssAngleTransform extends GradientTransform {
  const CssAngleTransform(this.degrees);

  final double degrees;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final a = degrees * math.pi / 180;
    final length =
        (bounds.width * math.sin(a)).abs() +
        (bounds.height * math.cos(a)).abs();
    final scale = bounds.width == 0 ? 1.0 : length / bounds.width;
    final c = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..rotateZ(a - math.pi / 2)
      ..scaleByDouble(scale, 1, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}

LinearGradient cssLinearGradient(
  double degrees,
  List<Color> colors, [
  List<double>? stops,
]) {
  return LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: colors,
    stops: stops,
    transform: CssAngleTransform(degrees),
  );
}

class CssEllipseTransform extends GradientTransform {
  const CssEllipseTransform({
    required this.rx,
    required this.ry,
    required this.at,
  });

  final double rx;
  final double ry;

  final Offset at;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final r = bounds.shortestSide / 2;
    if (r == 0) return Matrix4.identity();
    final c = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(
        bounds.left + bounds.width * at.dx,
        bounds.top + bounds.height * at.dy,
        0,
        1,
      )
      ..scaleByDouble(bounds.width * rx / r, bounds.height * ry / r, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}

RadialGradient cssRadialGradient({
  required double rx,
  required double ry,
  required Offset at,
  required List<Color> colors,
  List<double>? stops,
}) {
  return RadialGradient(
    radius: 0.5,
    colors: colors,
    stops: stops,
    transform: CssEllipseTransform(rx: rx, ry: ry, at: at),
  );
}
