import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_icon.dart';
import 'tappable.dart';

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.leading,
    required this.content,
    this.onTap,
    this.chevron = false,
    this.chevronColor,
  });

  ListRow.action({
    super.key,
    required String icon,
    required String label,
    required this.onTap,
  }) : leading = AppIcon(icon),
       content = Text(label, style: AppTextStyles.bodySemi),
       chevron = true,
       chevronColor = null;

  final Widget leading;
  final Widget content;
  final VoidCallback? onTap;
  final bool chevron;
  final Color? chevronColor;

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.listRowMinHeight,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.g12),
        child: Row(
          spacing: AppDimensions.g12,
          children: [
            leading,
            Expanded(child: content),
            if (chevron)
              AppIcon.small(
                AppIcons.chevron,
                flipInRtl: true,
                color: chevronColor ?? AppColors.text,
              ),
          ],
        ),
      ),
    );
    return onTap == null ? row : Tappable(onTap: onTap, child: row);
  }
}
