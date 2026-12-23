import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import 'app_icon.dart';
import 'tappable.dart';

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.color = AppColors.text,
    this.flipInRtl = false,
  });

  final String icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color color;
  final bool flipInRtl;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onPressed,
      semanticLabel: tooltip,
      child: SizedBox.square(
        dimension: AppDimensions.tapTarget,
        child: Center(
          child: AppIcon(icon, color: color, flipInRtl: flipInRtl),
        ),
      ),
    );
  }
}
