import 'package:flutter/material.dart';

import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/labeled_section.dart';
import '../../../../core/data/app_store.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../data/booking_models.dart';
import 'slot_grid.dart';

class DaySlots extends StatelessWidget {
  const DaySlots({
    super.key,
    required this.day,
    required this.slots,
    required this.selected,
    required this.onSelected,
  });

  final int day;
  final List<SlotDto> slots;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final date = AppStore.dayStart(day);
    final free = {for (final s in slots) s.time};
    final times = {
      for (var m = 10 * 60; m < 23 * 60; m += AvailabilityQuery.stepMinutes)
        DateTime(date.year, date.month, date.day, m ~/ 60, m % 60),
      ...free,
    }.toList()..sort();

    List<TimeSlot> slotsWhere(bool Function(DateTime time) test) => [
      for (final time in times.where(test))
        TimeSlot(
          label: fmt.timeOnly(time),
          semanticLabel: fmt.time(time),
          available: free.contains(time),
          selected: selected == time,
          onTap: () => onSelected(time),
        ),
    ];

    final am = slotsWhere((time) => time.hour < 12);
    final pm = slotsWhere((time) => time.hour >= 12);
    final hasAm = am.any((s) => s.available);
    final hasPm = pm.any((s) => s.available);
    if (!hasAm && !hasPm) return MutedMessageCard(t.noSlots);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        if (hasAm)
          LabeledSection(
            label: t.morningS,
            children: [SlotGrid(slots: am)],
          ),
        if (hasPm)
          LabeledSection(
            label: t.eveningS,
            children: [SlotGrid(slots: pm)],
          ),
      ],
    );
  }
}
