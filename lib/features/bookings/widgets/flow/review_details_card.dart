import 'package:flutter/material.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/key_value_list.dart';
import '../../../../core/data/models/booking_draft.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_text_styles.dart';

class ReviewDetailsCard extends StatelessWidget {
  const ReviewDetailsCard({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final store = context.store;
    final original = draft.original;
    final staffName =
        store.catalog?.staffMember(draft.staffId)?.name ??
        (draft.staffId != null ? original?.staffName : null) ??
        t.anyAssigned;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 18),
      child: DividedColumn(
        children: [
          KeyValueRow(label: t.salonL, value: store.salon?.name ?? ''),
          if (original != null)
            KeyValueRow(
              label: t.oldTime,
              valueWidget: Text(
                fmt.fullWhen(original.at),
                textAlign: TextAlign.end,
                style: AppTextStyles.strike.copyWith(fontSize: 14),
              ),
            ),
          KeyValueRow(
            label: t.whenL,
            value: draft.time != null ? fmt.fullWhen(draft.time!) : '',
          ),
          KeyValueRow(label: t.staffL, value: staffName),
        ],
      ),
    );
  }
}
