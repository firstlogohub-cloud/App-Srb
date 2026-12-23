import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';

class ReadOnlyField extends StatelessWidget {
  const ReadOnlyField(this.value, {super.key});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimensions.fieldHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.g14),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border, width: 1.5),
        borderRadius: AppRadius.all(AppRadius.r16),
      ),
      child: Text(value, style: AppTextStyles.body),
    );
  }
}
