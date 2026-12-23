import 'package:flutter/material.dart';

import '../../../common/widgets/resource_error.dart';
import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/segmented_tabs.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import '../models/booking_view.dart';
import '../widgets/booking_details_sheet.dart';
import '../widgets/booking_tile.dart';

class BookingsTab extends StatelessWidget {
  const BookingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final store = context.store;
    final up = store.upcomingBookings();
    final past = store.pastBookings();
    final showUp = store.bookingsSegment == BookingsSegment.upcoming;
    final list = showUp ? up : past;
    final resource = showUp ? SalonResource.upcoming : SalonResource.past;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(t.tBks, style: AppTextStyles.h1),
        ),
        SegmentedTabs(
          labels: ['${t.up} (${up.length})', '${t.past} (${past.length})'],
          selected: store.bookingsSegment.index,
          onChanged: (i) => store.setBookingsSegment(BookingsSegment.values[i]),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimensions.g12,
          children: [
            for (final b in list)
              BookingTile(
                booking: BookingView.of(b, t, fmt),
                stars: b.rating?.stars,
                awaitsRating: b.canRate,
                onTap: () => showBookingDetailsSheet(context, b.ref),
              ),
            if (showUp && up.isNotEmpty && store.catalog?.policyHours != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  t.policy(h: fmt.hours(store.catalog!.policyHours!)),
                  style: AppTextStyles.xsMuted,
                ),
              ),
            if (store.resourceError(resource) != null)
              ResourceError(resource, hasData: list.isNotEmpty),
            if (showUp && up.isEmpty && store.resourceError(resource) == null)
              EmptyStateCard(
                icon: AppIcons.calendar,
                title: t.noUp,
                message: t.noUpD,
                action: AppButton(
                  label: t.bookNow,
                  onPressed: () => AppNavigator.openBooking(context),
                ),
              ),
            if (!showUp &&
                past.isEmpty &&
                store.resourceError(resource) == null)
              MutedMessageCard(t.noPast),
          ],
        ),
      ],
    );
  }
}
