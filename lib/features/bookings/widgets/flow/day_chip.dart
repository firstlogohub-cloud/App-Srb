import 'package:flutter/material.dart';

import '../../../../common/widgets/tappable.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';

class DayChip extends StatelessWidget {
  const DayChip({
    super.key,
    required this.top,
    required this.number,
    required this.month,
    required this.selected,
    required this.onTap,
  });

  final String top;
  final String number;
  final String month;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sub = AppTextStyles.dayText.copyWith(
      color: selected ? AppColors.white(0.85) : null,
    );
    return Semantics(
      selected: selected,
      child: Tappable(
        onTap: onTap,
        child: Container(
          width: AppDimensions.dayWidth,
          height: AppDimensions.dayHeight,
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : AppColors.surface,
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.borderSoft,
              width: 1.5,
            ),
            borderRadius: AppRadius.all(AppRadius.r16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                top,
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: sub,
              ),
              Text(
                number,
                style: AppTextStyles.dayNumber.copyWith(
                  color: selected ? Colors.white : AppColors.text,
                ),
              ),
              Text(
                month,
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: sub,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
