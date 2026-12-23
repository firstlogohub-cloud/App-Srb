import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/app_tile.dart';
import '../../../common/widgets/icon_box.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import '../models/loyalty_value_text.dart';

class PointsTile extends StatelessWidget {
  const PointsTile({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    return AppTile(
      onTap: () => AppNavigator.openLoyalty(context, store.salonId!),
      children: [
        const IconBox(AppIcons.diamond),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.ptsTitle, style: AppTextStyles.label),
              Text.rich(
                TextSpan(
                  text: context.fmt.points(store.salonLoyalty?.points),
                  children: [
                    TextSpan(
                      text: ' ${t.ptsUnit}',
                      style: AppTextStyles.smallMuted.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                style: AppTextStyles.pointsValue,
              ),
              Text(
                loyaltyWorthText(store.salonLoyalty, t, context.fmt),
                style: AppTextStyles.xsAccent,
              ),
            ],
          ),
        ),
        const AppIcon.small(
          AppIcons.chevron,
          flipInRtl: true,
          color: AppColors.textMuted,
        ),
      ],
    );
  }
}
