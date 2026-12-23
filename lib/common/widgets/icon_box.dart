import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import 'app_icon.dart';

class IconBox extends StatelessWidget {
  const IconBox(
    this.icon, {
    super.key,
    this.size = AppDimensions.contactIcon,
    this.radius = AppRadius.r14,
    this.iconSize = AppDimensions.icon,
    this.background = AppColors.accentSoft,
    this.color = AppColors.brand,
  });

  final String icon;
  final double size;
  final double radius;
  final double iconSize;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.all(radius),
      ),
      child: AppIcon(icon, size: iconSize, color: color),
    );
  }
}
