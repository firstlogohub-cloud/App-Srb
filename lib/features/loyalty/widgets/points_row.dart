import 'package:flutter/material.dart';

import '../../../common/widgets/icon_box.dart';
import '../../../common/widgets/list_row.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';

class PointsRow extends StatelessWidget {
  const PointsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final points = context.fmt.points(store.salonLoyalty?.points);
    return ListRow(
      onTap: () => AppNavigator.openLoyalty(context, store.salonId!),
      chevron: true,
      chevronColor: AppColors.textMuted,
      leading: const IconBox(
        AppIcons.diamond,
        size: AppDimensions.rowIcon,
        radius: AppRadius.r12,
      ),
      content: Row(
        spacing: AppDimensions.g12,
        children: [
          Expanded(child: Text(t.ptsTitle, style: AppTextStyles.bodySemi)),
          StatusBadge('$points ${t.ptsUnit}', tone: BadgeTone.accent),
        ],
      ),
    );
  }
}
