import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_sheet.dart';
import '../../../common/widgets/key_value_list.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import '../../ratings/widgets/booking_rating_box.dart';
import '../../ratings/widgets/rate_visit_sheet.dart';
import '../models/booking_view.dart';
import 'cancel_booking_sheet.dart';

void showBookingDetailsSheet(BuildContext context, String ref) =>
    showAppSheet<void>(context, (_) => BookingDetailsSheet(bookingRef: ref));

class BookingDetailsSheet extends StatelessWidget {
  const BookingDetailsSheet({super.key, required this.bookingRef});

  final String bookingRef;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final booking = context.store.booking(bookingRef);
    if (booking == null) {
      return AppSheet(children: [Text(t.bookingGone)]);
    }
    final b = BookingView.of(booking, t, context.fmt);
    final nav = Navigator.of(context);

    void closeThen(void Function(BuildContext ctx) action) {
      final root = nav.context;
      nav.pop();
      action(root);
    }

    return AppSheet(
      children: [
        Row(
          spacing: AppDimensions.g8,
          children: [
            Expanded(child: Text(t.bkDetails, style: AppTextStyles.h2)),
            StatusBadge(b.badge, tone: b.tone),
          ],
        ),
        DividedColumn(
          children: [
            KeyValueRow(label: t.whenL, value: b.whenFull),
            KeyValueRow(label: t.staffL, value: b.staff),
            for (final (name, how) in b.items)
              KeyValueRow(label: name, value: how),
            KeyValueRow(label: t.ref, value: b.ref, ltrValue: true),
          ],
        ),
        if (booking.rating case final rating?) BookingRatingBox(rating: rating),
        if (booking.canRate)
          AppButton(
            label: t.rateBtn,
            onPressed: () => closeThen((ctx) => showRateVisitSheet(ctx, b.ref)),
          ),
        if (b.isUpcoming)
          Column(
            spacing: AppDimensions.g8,
            children: [
              AppButton.secondary(
                label: t.resch,
                onPressed: () => closeThen(
                  (ctx) => b.canReschedule
                      ? AppNavigator.openBooking(ctx, rescheduleRef: b.ref)
                      : ctx.showToast(ctx.readT.cannotResch),
                ),
              ),
              AppButton.ghost(
                label: t.cancelBk,
                foreground: AppColors.danger,
                onPressed: () => closeThen(
                  (ctx) => b.canCancel
                      ? showCancelBookingSheet(ctx, b.ref)
                      : ctx.showToast(ctx.readT.cannotCancel),
                ),
              ),
            ],
          )
        else
          AppButton.secondary(
            label: t.rebook,
            onPressed: () => closeThen(
              (ctx) => AppNavigator.openBooking(
                ctx,
                preselectedServiceId: b.firstServiceId,
              ),
            ),
          ),
      ],
    );
  }
}
