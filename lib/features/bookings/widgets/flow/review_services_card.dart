import 'package:flutter/material.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/key_value_list.dart';
import '../../../../core/data/models/booking_draft.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_colors.dart';

class ReviewServicesCard extends StatelessWidget {
  const ReviewServicesCard({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final catalog = context.store.catalog;
    final original = draft.original;
    final items = original != null
        ? [for (final i in original.items) (i.name, fmt.money(i.price))]
        : [
            for (final s in draft.selected.map((id) => catalog?.service(id)))
              if (s != null) (s.name, fmt.money(s.price)),
          ];
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 18),
      child: DividedColumn(
        children: [
          KeyValueRow(
            label: context.t.svcsL,
            labelColor: AppColors.text,
            labelWeight: FontWeight.w600,
            bottomPadding: 4,
          ),
          for (final (name, price) in items)
            KeyValueRow(label: name, labelColor: AppColors.text, value: price),
        ],
      ),
    );
  }
}
