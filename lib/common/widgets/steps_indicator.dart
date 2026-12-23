import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';

class StepsIndicator extends StatelessWidget {
  const StepsIndicator({super.key, required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        spacing: AppDimensions.g6,
        children: [
          for (var i = 0; i < total; i++)
            Expanded(
              child: Container(
                height: AppDimensions.stepHeight,
                decoration: BoxDecoration(
                  color: i < done ? AppColors.accent : AppColors.stepOff,
                  borderRadius: AppRadius.all(AppRadius.r2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
