import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/data/models/booking_rating.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import 'app_icon.dart';
import 'tappable.dart';

class StarPicker extends StatelessWidget {
  const StarPicker({super.key, this.stars = 0, required this.onPicked});

  final int stars;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppDimensions.g2,
      children: [
        for (var n = 1; n <= BookingRating.maxStars; n++)
          Tappable(
            onTap: () => onPicked(n),
            semanticLabel: '$n / ${BookingRating.maxStars}',
            child: SizedBox.square(
              dimension: AppDimensions.starButton,
              child: Center(
                child: AppIcon(
                  n <= stars ? AppIcons.starFilled : AppIcons.starOutline,
                  size: AppDimensions.star,
                  color: n <= stars ? AppColors.accent : AppColors.starOff,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$stars / ${BookingRating.maxStars}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 1,
        children: [
          for (var n = 1; n <= BookingRating.maxStars; n++)
            AppIcon(
              AppIcons.starSmall,
              size: AppDimensions.iconTiny,
              color: n <= stars ? AppColors.accent : AppColors.borderStrong,
            ),
        ],
      ),
    );
  }
}
