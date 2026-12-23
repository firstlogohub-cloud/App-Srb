import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_icon.dart';

class ErrorText extends StatelessWidget {
  const ErrorText(
    this.message, {
    super.key,
    this.withIcon = false,
    this.centered = false,
  });

  final String message;
  final bool withIcon;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: centered
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        spacing: AppDimensions.g6,
        children: [
          if (withIcon)
            const AppIcon.small(AppIcons.alert, color: AppColors.danger),
          Flexible(
            child: Text(
              message,
              textAlign: centered ? TextAlign.center : TextAlign.start,
              style: AppTextStyles.error,
            ),
          ),
        ],
      ),
    );
  }
}
