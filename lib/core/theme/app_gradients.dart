import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'css_gradient.dart';

abstract final class AppGradients {
  static final primary = cssLinearGradient(135, const [
    AppColors.gradientStart,
    AppColors.gradientEnd,
  ]);

  static final header = cssLinearGradient(
    150,
    const [AppColors.gradientStart, AppColors.headerMid, AppColors.headerEnd],
    const [0, 0.45, 1],
  );

  static final headerShine = cssRadialGradient(
    rx: 1.2,
    ry: 0.9,
    at: const Offset(1, 0),
    colors: [AppColors.white(0.20), AppColors.white(0)],
    stops: const [0, 0.45],
  );

  static final headerGlow = cssRadialGradient(
    rx: 0.9,
    ry: 0.8,
    at: const Offset(0, 1),
    colors: [AppColors.headerGlow, AppColors.headerGlow.withValues(alpha: 0)],
    stops: const [0, 0.6],
  );

  static final headerOrb = RadialGradient(
    colors: [AppColors.white(0.14), AppColors.white(0)],
    stops: const [0, 0.7],
  );

  static const skeleton = [
    AppColors.segmentBackground,
    AppColors.skeletonHighlight,
    AppColors.segmentBackground,
  ];
}
