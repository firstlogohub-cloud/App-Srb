import 'package:flutter/material.dart';

import '../../../../common/widgets/labeled_section.dart';
import '../../../../core/data/models/salon.dart';
import '../../../../core/data/models/subscription.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_dimensions.dart';
import 'payment_option_tile.dart';
import 'plan_contents_card.dart';

class BuySummaryStep extends StatelessWidget {
  const BuySummaryStep({
    super.key,
    required this.plan,
    required this.payment,
    required this.onPayment,
  });

  final Plan plan;
  final PaymentMethod payment;
  final ValueChanged<PaymentMethod> onPayment;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        PlanContentsCard(plan: plan),
        LabeledSection(
          label: t.payHow,
          children: [
            for (final (method, title, description) in [
              (PaymentMethod.salon, t.paySalon, t.paySalonD),
              (PaymentMethod.online, t.payNow, t.payNowD),
            ])
              PaymentOptionTile(
                title: title,
                description: description,
                selected: payment == method,
                onTap: () => onPayment(method),
              ),
          ],
        ),
      ],
    );
  }
}
