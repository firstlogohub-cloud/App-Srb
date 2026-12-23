import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.child,
    this.size = AppDimensions.avatar,
    this.background = AppColors.neutralFill,
    this.foreground = AppColors.textSecondary,
    this.fontSize = 15,
  });

  final Widget child;
  final double size;
  final Color background;
  final Color foreground;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: DefaultTextStyle(
        style: AppTextStyles.bodyBold.copyWith(
          color: foreground,
          fontSize: fontSize,
        ),
        child: child,
      ),
    );
  }
}
