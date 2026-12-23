import 'package:flutter/material.dart';

import '../../../common/widgets/icon_box.dart';
import '../../../common/widgets/list_row.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/notification_models.dart';

class NotificationRow extends StatelessWidget {
  const NotificationRow({super.key, required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, background, color) = switch (item.kind) {
      NotificationKind.bookingConfirmed => (
        AppIcons.check,
        AppColors.okBackground,
        AppColors.okText,
      ),
      NotificationKind.bookingRejected || NotificationKind.packageRejected => (
        AppIcons.close,
        AppColors.redBackground,
        AppColors.redText,
      ),
      NotificationKind.bookingReminder => (
        AppIcons.clock,
        AppColors.accentSoft,
        AppColors.brand,
      ),
      NotificationKind.packageConfirmed => (
        AppIcons.ticket,
        AppColors.okBackground,
        AppColors.okText,
      ),
      NotificationKind.other => (
        AppIcons.bell,
        AppColors.accentSoft,
        AppColors.brand,
      ),
    };
    return ListRow(
      onTap: onTap,
      leading: IconBox(
        icon,
        size: AppDimensions.chipHeight,
        radius: AppRadius.r12,
        iconSize: AppDimensions.iconSmall,
        background: background,
        color: color,
      ),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimensions.g8,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppTextStyles.smallBold),
                if (item.body.isNotEmpty)
                  Text(item.body, style: AppTextStyles.small),
                Text(
                  context.fmt.fullWhen(item.createdAt),
                  style: AppTextStyles.xsMuted,
                ),
              ],
            ),
          ),
          if (!item.read)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
