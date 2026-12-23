import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/app_spinner.dart';
import '../../../../common/widgets/error_text.dart';
import '../../../../common/widgets/note_box.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/data/app_store.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/booking_flow_cubit.dart';
import 'day_slots.dart';
import 'day_strip.dart';

class DateTimeStep extends StatelessWidget {
  const DateTimeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<BookingFlowCubit>();
    final t = context.t;
    final f = flow.state;
    final maxDay = BookingFlowCubit.lastDay(context.store, f);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        Text(t.s3, style: AppTextStyles.h2),
        DayStrip(maxDay: maxDay, selected: f.day, onSelected: flow.selectDay),
        if (BookingFlowCubit.isLimited(maxDay))
          NoteBox.text(
            t.limitNote(d: context.fmt.shortDate(AppStore.dayStart(maxDay))),
            tone: NoteTone.info,
            icon: AppIcons.info,
          ),
        if (f.error != null) ErrorText(f.error!),
        if (f.loadingSlots)
          const Padding(
            padding: EdgeInsets.all(AppDimensions.g24),
            child: Center(child: AppSpinner(dark: true)),
          )
        else if (f.slotsError != null) ...[
          NoteBox.text(f.slotsError!),
          AppButton.secondary(label: t.retry, onPressed: flow.loadSlots),
        ] else
          DaySlots(
            day: f.day,
            slots: f.availability?.slots ?? const [],
            selected: f.time,
            onSelected: flow.selectTime,
          ),
      ],
    );
  }
}
