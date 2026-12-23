import 'package:flutter/material.dart';

import '../../../common/widgets/star_rating.dart';
import '../../../core/data/models/booking_rating.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class BookingRatingBox extends StatelessWidget {
  const BookingRatingBox({super.key, required this.rating});

  final BookingRating rating;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.g12,
        horizontal: AppDimensions.g14,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.all(AppRadius.r16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g4,
        children: [
          Row(
            spacing: AppDimensions.g8,
            children: [
              Expanded(child: Text(t.yourRating, style: AppTextStyles.label)),
              StarRow(rating.stars),
              Text(t.starWord(rating.stars), style: AppTextStyles.smallBold),
            ],
          ),
          if (rating.comment.isNotEmpty)
            Text(rating.comment, style: AppTextStyles.small),
        ],
      ),
    );
  }
}
