import 'package:flutter/material.dart';

import '../../../common/widgets/app_tile.dart';
import '../../../common/widgets/star_rating.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/booking_view.dart';
import 'date_badge.dart';

class BookingTile extends StatelessWidget {
  const BookingTile({
    super.key,
    required this.booking,
    required this.onTap,
    this.stars,
    this.awaitsRating = false,
  });

  final BookingView booking;
  final int? stars;
  final bool awaitsRating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return AppTile(
      onTap: onTap,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DateBadge(day: b.day, month: b.month),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppDimensions.g4,
            children: [
              Row(
                spacing: AppDimensions.g8,
                children: [
                  Expanded(child: Text(b.time, style: AppTextStyles.bodyBold)),
                  StatusBadge(b.badge, tone: b.tone),
                ],
              ),
              Text(b.names, style: AppTextStyles.small),
              Text(
                [
                  b.staffLine,
                  b.payLine,
                ].where((line) => line.isNotEmpty).join(' · '),
                style: AppTextStyles.xsMuted,
              ),
              if (stars case final stars?)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StarRow(stars),
                ),
              if (awaitsRating)
                Text(context.t.toRate, style: AppTextStyles.xsAccent),
            ],
          ),
        ),
      ],
    );
  }
}
