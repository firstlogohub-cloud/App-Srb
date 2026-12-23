import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';

enum BadgeTone { ok, wait, mute, red, accent }

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.tone = BadgeTone.ok});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      BadgeTone.ok => (AppColors.okBackground, AppColors.okText),
      BadgeTone.wait => (AppColors.waitBackground, AppColors.waitText),
      BadgeTone.mute => (AppColors.neutralFill, AppColors.textSecondary),
      BadgeTone.red => (AppColors.redBackground, AppColors.redText),
      BadgeTone.accent => (AppColors.accentSoft, AppColors.accent),
    };
    return Container(
      height: AppDimensions.badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.g10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.all(AppRadius.r12),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        style: AppTextStyles.badge.copyWith(color: fg),
      ),
    );
  }
}
