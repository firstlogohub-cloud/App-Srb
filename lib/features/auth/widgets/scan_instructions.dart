import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class ScanInstructions extends StatelessWidget {
  const ScanInstructions({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      spacing: AppDimensions.g4,
      children: [
        Text(
          t.scanT,
          textAlign: TextAlign.center,
          style: AppTextStyles.h2.copyWith(color: Colors.white),
        ),
        Text(
          t.scanD,
          textAlign: TextAlign.center,
          style: AppTextStyles.note.copyWith(color: AppColors.white(0.75)),
        ),
      ],
    );
  }
}
