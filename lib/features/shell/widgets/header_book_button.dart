import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/press_scale.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

class HeaderBookButton extends StatelessWidget {
  const HeaderBookButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: PressScale(
        onTap: onPressed,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.buttonHeight,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.all(AppRadius.r16),
            boxShadow: AppShadows.heroButton,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppDimensions.g8,
            children: [
              const AppIcon(AppIcons.calendarPlus, color: AppColors.brand),
              Text(label, style: AppTextStyles.heroCta),
            ],
          ),
        ),
      ),
    );
  }
}
