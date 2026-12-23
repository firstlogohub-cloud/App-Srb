import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_dimensions.dart';

class DateBadge extends StatelessWidget {
  const DateBadge({super.key, required this.day, required this.month});

  final String day;
  final String month;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.dateBadgeWidth,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: AppRadius.all(AppRadius.r16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            style: AppTextStyles.dateBadgeDay.copyWith(color: AppColors.brand),
          ),
          Text(
            month,
            textAlign: TextAlign.center,
            style: AppTextStyles.dateBadgeMonth.copyWith(
              color: AppColors.brand,
            ),
          ),
        ],
      ),
    );
  }
}
