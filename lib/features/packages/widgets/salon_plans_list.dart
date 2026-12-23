import 'package:flutter/material.dart';

import '../../../common/widgets/resource_error.dart';
import '../../../common/widgets/app_chip.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../core/data/models/salon.dart';
import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import 'plan_card.dart';

class SalonPlansList extends StatelessWidget {
  const SalonPlansList({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final plans = store.catalog?.plans ?? const <Plan>[];
    final filter = store.planFilter;
    final shown = plans
        .where((p) => filter == null || p.kind == filter)
        .toList();
    final chips = <(PlanKind?, String)>[
      (null, t.all),
      (PlanKind.monthly, t.kMo),
      (PlanKind.quarterly, t.kQt),
      (PlanKind.yearly, t.kYr),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g12,
      children: [
        ChipsRow(
          children: [
            for (final (kind, label) in chips)
              AppChip(
                label: label,
                selected: filter == kind,
                onTap: () => store.setPlanFilter(kind),
              ),
          ],
        ),
        for (final plan in shown)
          PlanCard(
            plan: plan,
            onChoose: () => AppNavigator.openBuy(context, plan.id),
          ),
        if (store.resourceError(SalonResource.offers) != null)
          ResourceError(SalonResource.offers, hasData: plans.isNotEmpty)
        else if (shown.isEmpty)
          MutedMessageCard(t.noPlans),
        Text(t.vat, textAlign: TextAlign.center, style: AppTextStyles.xsMuted),
      ],
    );
  }
}
