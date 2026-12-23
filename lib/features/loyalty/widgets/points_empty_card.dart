import 'package:flutter/material.dart';

import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class PointsEmptyCard extends StatelessWidget {
  const PointsEmptyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        spacing: AppDimensions.g12,
        children: [
          const EmptyIcon(AppIcons.diamond, color: AppColors.accent),
          Text(
            t.ptsEmptyT,
            textAlign: TextAlign.center,
            style: AppTextStyles.title17,
          ),
          Text(
            t.ptsEmptyD,
            textAlign: TextAlign.center,
            style: AppTextStyles.smallMuted,
          ),
        ],
      ),
    );
  }
}
