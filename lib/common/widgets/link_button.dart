import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_icon.dart';
import 'tappable.dart';

class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.accent,
  });

  final String label;
  final VoidCallback onPressed;
  final String? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppDimensions.tapTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.g4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppDimensions.g6,
            children: [
              if (icon != null) AppIcon.small(icon!, color: color),
              Text(label, style: AppTextStyles.link.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
