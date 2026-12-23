import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/app_chip.dart';
import '../../../common/widgets/key_value_list.dart';
import '../../../common/widgets/load_error_card.dart';
import '../../../common/widgets/note_box.dart';
import '../../../common/widgets/skeleton.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../state/loyalty_cubit.dart';
import 'loyalty_entry_row.dart';
import 'points_empty_card.dart';

class LoyaltyHistory extends StatelessWidget {
  const LoyaltyHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<LoyaltyCubit>();
    final state = cubit.state;
    if (state.entries.isEmpty) {
      if (state.historyLoading) return const Skeleton(height: 120);
      if (state.historyError == null && !state.historyIncomplete) {
        return const PointsEmptyCard();
      }
    }
    final shown = state.shownEntries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g12,
      children: [
        Text(t.ptsHist, style: AppTextStyles.h2),
        if (state.entries.isNotEmpty) ...[
          ChipsRow(
            children: [
              for (final (filter, label) in [
                (PointsFilter.all, t.all),
                (PointsFilter.earned, t.fEarn),
                (PointsFilter.used, t.fUsed),
              ])
                AppChip(
                  label: label,
                  selected: state.filter == filter,
                  onTap: () => cubit.show(filter),
                ),
            ],
          ),
          if (shown.isNotEmpty || state.nextOffset == null)
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
              child: shown.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.g16,
                      ),
                      child: Text(
                        t.ptsNone,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.smallMuted,
                      ),
                    )
                  : DividedColumn(
                      children: [
                        for (final entry in shown)
                          LoyaltyEntryRow(entry: entry),
                      ],
                    ),
            ),
        ],
        if (state.historyIncomplete) NoteBox.text(t.someDataMissing),
        if (state.historyError case final error?)
          LoadErrorCard(
            error: error,
            onRetry: () => unawaited(cubit.retryHistory()),
          )
        else if (state.nextOffset != null)
          AppButton.secondary(
            label: t.ptsMore,
            loading: state.historyLoading,
            onPressed: () => unawaited(cubit.loadMore()),
          ),
      ],
    );
  }
}
