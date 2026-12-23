import 'package:flutter/material.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/key_value_list.dart';
import '../../../../core/data/models/salon.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../plan_price_row.dart';

class PlanContentsCard extends StatelessWidget {
  const PlanContentsCard({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Row(
            spacing: AppDimensions.g8,
            children: [
              Expanded(child: Text(t.incl, style: AppTextStyles.label)),
              Text(
                plan.neverExpires
                    ? t.neverExpires
                    : t.validFor(d: fmt.days(plan.days)),
                style: AppTextStyles.xsMuted,
              ),
            ],
          ),
          DividedColumn(
            children: [
              for (final item in plan.items)
                KeyValueRow(
                  label: item.name,
                  labelColor: AppColors.text,
                  value: fmt.isArabic
                      ? fmt.visits(item.count)
                      : '${item.count} ×',
                ),
            ],
          ),
          PlanPriceRow(plan: plan),
          Text(t.vat, style: AppTextStyles.xsMuted),
        ],
      ),
    );
  }
}
