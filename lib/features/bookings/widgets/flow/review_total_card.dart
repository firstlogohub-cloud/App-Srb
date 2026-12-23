import 'package:flutter/material.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';

class ReviewTotalCard extends StatelessWidget {
  const ReviewTotalCard({
    super.key,
    required this.total,
    required this.packageServiceIds,
  });

  final double total;
  final List<int> packageServiceIds;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g8,
        children: [
          if (packageServiceIds.isNotEmpty)
            _PackageUse(serviceIds: packageServiceIds),
          if (total > 0)
            _AmountRow(
              label: t.atSalon,
              value: fmt.money(total),
              style: AppTextStyles.price.copyWith(fontSize: 18),
            )
          else
            Text(t.nothingDue, style: AppTextStyles.smallMuted),
        ],
      ),
    );
  }
}

class _PackageUse extends StatelessWidget {
  const _PackageUse({required this.serviceIds});

  final List<int> serviceIds;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final store = context.store;
    final balances = serviceIds
        .map((id) {
          final balance = store.balance(id);
          final name = store.catalog?.service(id)?.name ?? '';
          return '$name: ${t.leftOf(a: balance.left, b: balance.total)}';
        })
        .join(fmt.listSeparator);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g4,
      children: [
        _AmountRow(
          label: t.fromPkg,
          value: fmt.visits(serviceIds.length),
          style: AppTextStyles.bodyBold.copyWith(color: AppColors.accent),
        ),
        Text(balances, style: AppTextStyles.xsMuted),
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    required this.style,
  });

  final String label;
  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySemi),
        Text(value, style: style),
      ],
    );
  }
}
