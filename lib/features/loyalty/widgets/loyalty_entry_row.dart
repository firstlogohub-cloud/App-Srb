import 'package:flutter/material.dart';

import '../../../common/widgets/icon_box.dart';
import '../../../common/widgets/list_row.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/loyalty_models.dart';

class LoyaltyEntryRow extends StatelessWidget {
  const LoyaltyEntryRow({super.key, required this.entry});

  final LoyaltyEntry entry;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final earned = entry.points > 0;
    final color = earned ? AppColors.brand : AppColors.textMuted;
    return ListRow(
      leading: IconBox(
        earned ? AppIcons.plus : AppIcons.minus,
        size: AppDimensions.chipHeight,
        radius: AppRadius.r12,
        iconSize: AppDimensions.iconSmall,
        background: earned ? AppColors.accentSoft : AppColors.neutralFill,
        color: color,
      ),
      content: Row(
        spacing: AppDimensions.g12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.label, style: AppTextStyles.smallBold),
                Text(
                  [
                    fmt.shortDate(entry.createdAt),
                    if (entry.orderId case final order?) '$order',
                  ].join(' · '),
                  style: AppTextStyles.xsMuted,
                ),
              ],
            ),
          ),
          Text(
            '${earned ? '+' : '−'}${fmt.points(entry.points.abs())}',
            textDirection: TextDirection.ltr,
            style: AppTextStyles.title16.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
