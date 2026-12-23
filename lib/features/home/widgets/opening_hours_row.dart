import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class OpeningHoursRow extends StatelessWidget {
  const OpeningHoursRow({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: Row(
        spacing: AppDimensions.g12,
        children: [
          const AppIcon.small(AppIcons.clock, color: AppColors.textMuted),
          Expanded(child: Text(text, style: AppTextStyles.smallMuted)),
        ],
      ),
    );
  }
}
