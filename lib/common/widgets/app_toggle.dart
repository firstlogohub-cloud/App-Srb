import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';

class AppToggle extends StatelessWidget {
  const AppToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final VoidCallback onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 150);
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        onTap: onChanged,
        child: AnimatedContainer(
          duration: duration,
          width: AppDimensions.toggleWidth,
          height: AppDimensions.toggleHeight,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? AppColors.accent : AppColors.dashed,
            borderRadius: AppRadius.all(AppRadius.r15),
          ),
          child: AnimatedAlign(
            duration: duration,
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: AppDimensions.toggleKnob,
              height: AppDimensions.toggleKnob,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: AppShadows.toggleKnob,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
