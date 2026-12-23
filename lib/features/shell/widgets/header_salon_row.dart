import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/tappable.dart';
import '../../../common/widgets/salon_logo.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';

class HeaderSalonRow extends StatelessWidget {
  const HeaderSalonRow({
    super.key,
    required this.name,
    this.logoUrl = '',
    required this.area,
    required this.canSwitch,
    required this.onSwitch,
    required this.trailing,
  });

  final String name;
  final String logoUrl;
  final String area;
  final bool canSwitch;
  final VoidCallback onSwitch;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppDimensions.g12,
      children: [
        Container(
          width: 54,
          height: 54,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.white(0.95),
            borderRadius: AppRadius.all(AppRadius.r17),
            boxShadow: AppShadows.headerLogo,
          ),
          child: ClipRRect(
            borderRadius: AppRadius.all(AppRadius.r14),
            child: SalonLogo(name, url: logoUrl, size: 48),
          ),
        ),
        Expanded(
          child: Tappable(
            onTap: canSwitch ? onSwitch : null,
            semanticLabel: name,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.tapTarget,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    spacing: AppDimensions.g4,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headerName,
                        ),
                      ),
                      if (canSwitch)
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.white(0.18),
                            borderRadius: AppRadius.all(AppRadius.r7),
                          ),
                          child: const AppIcon.small(
                            AppIcons.chevronDown,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  Row(
                    spacing: AppDimensions.g4,
                    children: [
                      AppIcon(
                        AppIcons.pin,
                        size: AppDimensions.iconTiny,
                        color: AppColors.white(0.82),
                      ),
                      Flexible(
                        child: Text(area, style: AppTextStyles.headerSub),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        trailing,
        Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white(0.12),
            border: Border.all(color: AppColors.white(0.18)),
            borderRadius: AppRadius.all(AppRadius.r12),
          ),
          child: Image.asset(
            AppAssets.srbLogo,
            height: 18,
            semanticLabel: 'SRB',
          ),
        ),
      ],
    );
  }
}
