import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class OrDivider extends StatelessWidget {
  const OrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(height: 1, child: ColoredBox(color: AppColors.stepOff)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.g4),
      child: Row(
        spacing: AppDimensions.g12,
        children: [
          line,
          Text(label, style: AppTextStyles.smallMuted),
          line,
        ],
      ),
    );
  }
}
