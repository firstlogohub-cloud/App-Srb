import 'package:flutter/material.dart';

import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/star_rating.dart';
import '../../../common/widgets/tappable.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../bookings/models/booking_view.dart';
import 'rate_visit_sheet.dart';

class RatePromptCard extends StatelessWidget {
  const RatePromptCard({super.key, required this.booking});

  final BookingView booking;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final bonus = booking.ratingReward;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g8,
        children: [
          Row(
            spacing: AppDimensions.g8,
            children: [
              Expanded(child: Text(t.rateQ, style: AppTextStyles.bodyBold)),
              Tappable(
                onTap: () => store.hideRatePrompt(booking.ref),
                semanticLabel: t.later,
                child: const SizedBox.square(
                  dimension: AppDimensions.g24,
                  child: Center(child: AppIcon.small(AppIcons.close)),
                ),
              ),
            ],
          ),
          Text(
            [
              booking.whenFull,
              booking.names,
              if (booking.staffLine.isNotEmpty) booking.staff,
            ].join(' · '),
            style: AppTextStyles.xsMuted,
          ),
          StarPicker(
            onPicked: (stars) =>
                showRateVisitSheet(context, booking.ref, stars: stars),
          ),
          if (bonus > 0)
            Text(
              t.rateBonus(p: bonus),
              textAlign: TextAlign.center,
              style: AppTextStyles.xsAccent,
            ),
        ],
      ),
    );
  }
}
