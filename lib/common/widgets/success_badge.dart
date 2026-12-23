import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_shadows.dart';
import 'app_icon.dart';
import 'slide_up_in.dart';

class SuccessBadge extends StatelessWidget {
  const SuccessBadge({super.key}) : pending = false;

  const SuccessBadge.pending({super.key}) : pending = true;

  final bool pending;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: SlideUpIn(
        child: Container(
          width: AppDimensions.successBadge,
          height: AppDimensions.successBadge,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pending ? AppColors.pendingAmber : null,
            gradient: pending ? null : AppGradients.primary,
            boxShadow: AppShadows.success,
          ),
          child: AppIcon.large(
            pending ? AppIcons.clockPending : AppIcons.check,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
