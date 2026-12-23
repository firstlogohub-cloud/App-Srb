import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/key_value_list.dart';
import '../../../../common/widgets/success_badge.dart';
import '../../../../core/data/app_store.dart';
import '../../../../core/data/models/booking.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../routing/app_navigator.dart';
import '../../models/booking_view.dart';
import '../../state/booking_flow_cubit.dart';

class BookingDoneStep extends StatelessWidget {
  const BookingDoneStep({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<BookingFlowCubit>();
    final t = context.t;
    final f = flow.state;
    final status = f.done!.status;
    final d = BookingView.of(f.done!, t, context.fmt);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g16,
        children: [
          Center(
            child: status == BookingStatus.confirmed
                ? const SuccessBadge()
                : const SuccessBadge.pending(),
          ),
          Text(
            switch (status) {
              BookingStatus.pending =>
                f.isReschedule ? t.reschedPendingT : t.bookedPendingT,
              BookingStatus.confirmed =>
                f.isReschedule ? t.reschedT : t.bookedT,
              _ => d.badge,
            },
            textAlign: TextAlign.center,
            style: AppTextStyles.h1,
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${t.ref}: '),
                TextSpan(
                  text: AppFormatters.ltr(d.ref),
                  style: AppTextStyles.smallBold.copyWith(
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: AppTextStyles.smallMuted,
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 18),
            child: DividedColumn(
              children: [
                KeyValueRow(label: t.whenL, value: d.whenFull),
                KeyValueRow(label: t.staffL, value: d.staff),
                KeyValueRow(label: t.svcsL, value: d.names),
                KeyValueRow(label: t.paid, value: d.payLine),
              ],
            ),
          ),
          Text(
            switch (status) {
              BookingStatus.pending => t.reqSentNote,
              BookingStatus.confirmed => t.remind,
              BookingStatus.unknown => t.statusUnknownNote,
              _ => '',
            },
            textAlign: TextAlign.center,
            style: AppTextStyles.smallMuted,
          ),
          Column(
            spacing: AppDimensions.g8,
            children: [
              AppButton(
                label: t.viewBks,
                onPressed: () => AppNavigator.showTab(
                  context,
                  AppTab.bookings,
                  bookings: BookingsSegment.upcoming,
                ),
              ),
              AppButton.ghost(
                label: t.backHome,
                onPressed: () => AppNavigator.showTab(context, AppTab.home),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
