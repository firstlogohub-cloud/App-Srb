import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/data/models/salon.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import 'plan_price_row.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.onChoose});

  final Plan plan;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final kind = switch (plan.kind) {
      PlanKind.monthly => t.kMo,
      PlanKind.quarterly => t.kQt,
      PlanKind.yearly => t.kYr,
      null => null,
    };
    final validity = plan.neverExpires ? t.neverExpires : fmt.days(plan.days);
    final items = plan.items
        .map((item) => '${item.count} × ${item.name}')
        .join(fmt.listSeparator);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppDimensions.g8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.name, style: AppTextStyles.title17),
                    Text(
                      kind == null ? validity : '$kind · $validity',
                      style: AppTextStyles.smallMuted,
                    ),
                  ],
                ),
              ),
              if (plan.tag != null)
                StatusBadge(
                  plan.tag == PlanTag.popular ? t.popular : t.best,
                  tone: BadgeTone.accent,
                ),
            ],
          ),
          if (plan.description.isNotEmpty)
            Text(plan.description, style: AppTextStyles.smallMuted),
          Text(items, style: AppTextStyles.small),
          PlanPriceRow(plan: plan),
          AppButton(label: t.choose, onPressed: onChoose),
        ],
      ),
    );
  }
}
