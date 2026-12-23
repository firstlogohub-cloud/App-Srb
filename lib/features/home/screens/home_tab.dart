import 'package:flutter/material.dart';

import '../../../common/widgets/resource_error.dart';
import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../bookings/models/booking_view.dart';
import '../../bookings/widgets/booking_details_sheet.dart';
import '../../loyalty/widgets/points_tile.dart';
import '../../packages/widgets/package_details_sheet.dart';
import '../../ratings/widgets/rate_prompt_card.dart';
import '../../salons/models/opening_hours_text.dart';
import '../widgets/active_package_card.dart';
import '../widgets/next_appointment_card.dart';
import '../widgets/no_package_hint.dart';
import '../widgets/opening_hours_row.dart';
import '../widgets/pending_package_note.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final store = context.store;
    final active = store.activeSubscriptions();
    final pending = store.pendingSubscriptions();
    final upcoming = store.upcomingBookings();
    final hasNext = upcoming.isNotEmpty;
    final hasPkg = active.isNotEmpty;
    void goShop() =>
        store.openTab(AppTab.packages, packages: PackagesSegment.shop);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        if (pending.isNotEmpty)
          PendingPackageNote(
            title: t.pendingNote,
            text: t.pendingNoteD(
              a: pending.first.price == null
                  ? t.notSet
                  : fmt.money(pending.first.price!),
            ),
            onTap: () => showPackageDetailsSheet(context, pending.first.id),
          ),
        if (store.visitToRate case final visit?)
          RatePromptCard(booking: BookingView.of(visit, t, fmt)),
        if (hasNext)
          NextAppointmentCard(
            booking: BookingView.of(upcoming.first, t, fmt),
            title: t.nextAppt,
            detailsLabel: t.details,
            onDetails: () =>
                showBookingDetailsSheet(context, upcoming.first.ref),
          ),
        if (hasPkg)
          ActivePackageCard(
            subscription: active.first,
            onDetails: () => showPackageDetailsSheet(context, active.first.id),
          ),
        for (final (resource, hasData) in [
          (SalonResource.upcoming, hasNext),
          (SalonResource.packages, hasPkg || pending.isNotEmpty),
        ])
          if (store.resourceError(resource) != null)
            ResourceError(resource, hasData: hasData),
        if (store.showsLoyalty) const PointsTile(),
        if (hasNext && !hasPkg && pending.isEmpty && store.accountLoaded)
          NoPackageHint(label: t.noPkgHint, onTap: goShop),
        if (!hasNext && !hasPkg && store.accountLoaded)
          EmptyStateCard(
            icon: AppIcons.calendar,
            title: t.emptyHomeT,
            message: t.emptyHomeD,
            action: AppButton.secondary(label: t.browsePkgs, onPressed: goShop),
          ),
        OpeningHoursRow(
          text:
              '${t.hours}: ${openingHoursText(store.catalog?.workingHours ?? const [], t, fmt)}',
        ),
      ],
    );
  }
}
