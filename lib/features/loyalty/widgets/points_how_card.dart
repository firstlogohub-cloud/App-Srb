import 'package:flutter/material.dart';

import '../../../common/widgets/app_card.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class PointsHowCard extends StatelessWidget {
  const PointsHowCard({super.key, required this.rewardsRatings});

  final bool rewardsRatings;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Text(t.ptsHow, style: AppTextStyles.bodyBold),
          for (final (number, text) in [
            (1, rewardsRatings ? t.ptsHow1Rated : t.ptsHow1),
            (2, t.ptsHow2),
          ])
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimensions.g12,
              children: [
                Container(
                  width: AppDimensions.g24,
                  height: AppDimensions.g24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentSoft,
                  ),
                  child: Text(
                    '$number',
                    style: AppTextStyles.smallBold.copyWith(
                      color: AppColors.brand,
                    ),
                  ),
                ),
                Expanded(child: Text(text, style: AppTextStyles.small)),
              ],
            ),
        ],
      ),
    );
  }
}
