import 'package:flutter/material.dart';

import '../../../../common/widgets/app_chip.dart';
import '../../../../core/data/app_store.dart';
import '../../../../core/state/app_scope.dart';
import 'day_chip.dart';

class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.maxDay,
    required this.selected,
    required this.onSelected,
  });

  final int maxDay;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    return ChipsRow(
      bottomPadding: 6,
      children: [
        for (var d = 0; d <= maxDay; d++)
          DayChip(
            top: switch (d) {
              0 => t.today,
              1 => t.tomorrow,
              _ => fmt.weekdayShort(AppStore.dayStart(d)),
            },
            number: '${AppStore.dayStart(d).day}',
            month: fmt.monthShort(AppStore.dayStart(d)),
            selected: selected == d,
            onTap: () => onSelected(d),
          ),
      ],
    );
  }
}
