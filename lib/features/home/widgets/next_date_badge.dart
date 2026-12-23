import 'package:flutter/material.dart';

import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_dimensions.dart';

class NextDateBadge extends StatelessWidget {
  const NextDateBadge({
    super.key,
    required this.weekday,
    required this.day,
    required this.month,
  });

  final String weekday;
  final String day;
  final String month;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.nextDateWidth,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: AppRadius.all(AppRadius.r18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            weekday,
            textAlign: TextAlign.center,
            style: AppTextStyles.nextDateText,
          ),
          Text(day, style: AppTextStyles.nextDateDay),
          Text(
            month,
            textAlign: TextAlign.center,
            style: AppTextStyles.nextDateText,
          ),
        ],
      ),
    );
  }
}
