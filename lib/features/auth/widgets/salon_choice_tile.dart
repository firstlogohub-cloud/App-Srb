import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/app_tile.dart';
import '../../../common/widgets/salon_logo.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class SalonChoiceTile extends StatelessWidget {
  const SalonChoiceTile({
    super.key,
    required this.name,
    this.logoUrl = '',
    required this.area,
    required this.line,
    required this.onTap,
  });

  final String name;
  final String logoUrl;
  final String area;

  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      onTap: onTap,
      children: [
        SalonLogo.large(name, url: logoUrl),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppDimensions.g4,
            children: [
              Text(name, style: AppTextStyles.title16),
              Text(area, style: AppTextStyles.smallMuted),
              Text(
                line,
                style: AppTextStyles.xsSemi.copyWith(color: AppColors.accent),
              ),
            ],
          ),
        ),
        const Center(
          child: AppIcon(
            AppIcons.chevron,
            flipInRtl: true,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
