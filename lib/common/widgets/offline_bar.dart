import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_icon.dart';

class OfflineBar extends StatelessWidget {
  const OfflineBar({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: AppColors.offlineBackground,
        padding: EdgeInsets.fromLTRB(16, top > 8 ? top : 8, 16, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppDimensions.g8,
          children: [
            const AppIcon.small(AppIcons.wifiOff, color: AppColors.warnText),
            Flexible(child: Text(message, style: AppTextStyles.offline)),
          ],
        ),
      ),
    );
  }
}
