import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/app_tile.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class NoPackageHint extends StatelessWidget {
  const NoPackageHint({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      onTap: onTap,
      children: [
        const AppIcon(AppIcons.ticket, color: AppColors.accent),
        Expanded(child: Text(label, style: AppTextStyles.smallSemi)),
        const AppIcon.small(
          AppIcons.chevron,
          flipInRtl: true,
          color: AppColors.text,
        ),
      ],
    );
  }
}
