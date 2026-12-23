import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../bookings/models/booking_view.dart';
import 'next_date_badge.dart';

class NextAppointmentCard extends StatelessWidget {
  const NextAppointmentCard({
    super.key,
    required this.booking,
    required this.title,
    required this.detailsLabel,
    required this.onDetails,
  });

  final BookingView booking;
  final String title;
  final String detailsLabel;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.g16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: AppRadius.all(AppRadius.r22),
        boxShadow: AppShadows.nextCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g14,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.label),
              StatusBadge(booking.badge, tone: booking.tone),
            ],
          ),
          Row(
            spacing: AppDimensions.g16,
            children: [
              NextDateBadge(
                weekday: booking.weekday,
                day: booking.day,
                month: booking.month,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppDimensions.g4,
                  children: [
                    Text(booking.time, style: AppTextStyles.nextTime),
                    Text(booking.names, style: AppTextStyles.smallBold),
                    Text(booking.staffLine, style: AppTextStyles.xsMuted),
                    Text(booking.payLine, style: AppTextStyles.xsMuted),
                  ],
                ),
              ),
            ],
          ),
          AppButton.secondary(
            label: detailsLabel,
            minHeight: AppDimensions.buttonHeightNext,
            onPressed: onDetails,
          ),
        ],
      ),
    );
  }
}
