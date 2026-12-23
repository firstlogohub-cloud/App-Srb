import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/tappable.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class HeaderBellButton extends StatelessWidget {
  const HeaderBellButton({
    super.key,
    required this.unread,
    required this.label,
    required this.onPressed,
  });

  final int unread;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onPressed,
      semanticLabel: label,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.white(0.12),
                border: Border.all(color: AppColors.white(0.18)),
                borderRadius: AppRadius.all(AppRadius.r12),
              ),
              child: const AppIcon(
                AppIcons.bell,
                color: Colors.white,
                size: 20,
              ),
            ),
            if (unread > 0)
              PositionedDirectional(
                top: 0,
                end: 0,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: AppRadius.all(AppRadius.r12),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    style: AppTextStyles.xs.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
