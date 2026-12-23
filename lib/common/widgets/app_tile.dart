import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import 'dashed_border.dart';
import 'tappable.dart';

class AppTile extends StatelessWidget {
  const AppTile({
    super.key,
    required this.children,
    this.onTap,
    this.dashed = false,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final List<Widget> children;
  final VoidCallback? onTap;

  final bool dashed;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    Widget tile = Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: AppDimensions.tileMinHeight),
      padding: const EdgeInsets.all(AppDimensions.g14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: dashed ? null : Border.all(color: AppColors.border),
        borderRadius: AppRadius.all(AppRadius.r20),
      ),
      child: IntrinsicHeight(
        child: Row(
          spacing: AppDimensions.g12,
          crossAxisAlignment: crossAxisAlignment,
          children: children,
        ),
      ),
    );
    if (dashed) {
      tile = CustomPaint(
        foregroundPainter: const DashedBorderPainter(
          color: AppColors.border,
          width: 1,
          radius: AppRadius.r20,
        ),
        child: tile,
      );
    }
    return onTap == null ? tile : Tappable(onTap: onTap, child: tile);
  }
}
