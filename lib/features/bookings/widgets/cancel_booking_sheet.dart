import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_sheet.dart';
import '../../../common/widgets/app_spinner.dart';
import '../../../common/widgets/note_box.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/booking_view.dart';
import '../state/cancel_booking_cubit.dart';
import 'booking_details_sheet.dart';
import 'cancel_booking_actions.dart';
import 'cancel_impact_note.dart';

void showCancelBookingSheet(BuildContext context, String ref) =>
    showAppSheet<void>(context, (_) => CancelBookingSheet(bookingRef: ref));

class CancelBookingSheet extends StatelessWidget {
  const CancelBookingSheet({super.key, required this.bookingRef});

  final String bookingRef;

  void _onCancelled(BuildContext context, CancelBookingState state) {
    final t = context.readT;
    context.showToast(state.cancelled!.lateCancel ? t.cxDoneLate : t.cxDone);
    Navigator.of(context).pop();
  }

  void _keep(BuildContext context) {
    final nav = Navigator.of(context);
    final root = nav.context;
    nav.pop();
    showBookingDetailsSheet(root, bookingRef);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final booking = context.store.booking(bookingRef);
    final view = booking == null
        ? null
        : BookingView.of(booking, t, context.fmt);
    return BlocProvider(
      create: (context) =>
          CancelBookingCubit(context.readStore, context.liveStrings, bookingRef)
            ..load(),
      child: BlocConsumer<CancelBookingCubit, CancelBookingState>(
        listenWhen: (before, now) =>
            before.cancelled == null && now.cancelled != null,
        listener: _onCancelled,
        builder: (context, state) => PopScope(
          canPop: !state.cancelling,
          child: AppSheet(
            children: [
              Text(t.cxT, style: AppTextStyles.h2),
              if (view != null)
                Text(
                  '${view.whenFull} · ${view.names}',
                  style: AppTextStyles.smallMuted,
                ),
              if (state.loading) const Center(child: AppSpinner(dark: true)),
              if (state.preview case final preview?)
                CancelImpactNote(booking: booking, preview: preview),
              if (state.error case final error?) NoteBox.text(error),
              CancelBookingActions(onKeep: () => _keep(context)),
            ],
          ),
        ),
      ),
    );
  }
}
