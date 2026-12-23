import 'package:flutter/material.dart';

import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'status_badge.dart';

class PriceRow extends StatelessWidget {
  const PriceRow({
    super.key,
    required this.price,
    required this.basePrice,
    required this.saveLabel,
  });

  final String price;
  final String basePrice;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppDimensions.g8,
      children: [
        Expanded(
          child: Wrap(
            spacing: AppDimensions.g8,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(price, style: AppTextStyles.price),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(basePrice, style: AppTextStyles.strike),
              ),
            ],
          ),
        ),
        StatusBadge(saveLabel),
      ],
    );
  }
}
