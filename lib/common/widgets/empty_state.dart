import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_card.dart';
import 'app_icon.dart';

class EmptyIcon extends StatelessWidget {
  const EmptyIcon(
    this.icon, {
    super.key,
    this.background = AppColors.accentSoft,
    this.color = AppColors.brand,
  });

  final String icon;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.emptyIcon,
      height: AppDimensions.emptyIcon,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.all(AppRadius.r28),
      ),
      child: AppIcon.large(icon, color: color),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
  });

  final String icon;
  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        spacing: AppDimensions.g12,
        children: [
          EmptyIcon(icon, color: AppColors.accent),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.title17,
          ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.smallMuted,
          ),
          action,
        ],
      ),
    );
  }
}

class MutedMessageCard extends StatelessWidget {
  const MutedMessageCard(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: AppTextStyles.muted,
      ),
    );
  }
}
