import 'package:flutter/material.dart';

import '../../../common/widgets/price_row.dart';
import '../../../core/data/models/salon.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_text_styles.dart';

class PlanPriceRow extends StatelessWidget {
  const PlanPriceRow({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final original = plan.originalTotal;
    final percent = plan.savingPercent;
    if (original == null || percent == null) {
      return Text(fmt.money(plan.price), style: AppTextStyles.price);
    }
    return PriceRow(
      price: fmt.money(plan.price),
      basePrice: fmt.money(original),
      saveLabel: '${context.t.save} $percent%',
    );
  }
}
