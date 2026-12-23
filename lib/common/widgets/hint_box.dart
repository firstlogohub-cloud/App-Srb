import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';
import 'dashed_border.dart';

class HintBox extends StatelessWidget {
  const HintBox(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: const DashedBorderPainter(
        color: AppColors.dashed,
        width: 1.5,
        radius: AppRadius.r14,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Text(text, style: AppTextStyles.hint),
      ),
    );
  }
}
