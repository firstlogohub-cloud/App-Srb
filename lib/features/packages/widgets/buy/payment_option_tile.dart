import 'package:flutter/material.dart';

import '../../../../common/widgets/option_tile.dart';
import '../../../../core/theme/app_text_styles.dart';

class PaymentOptionTile extends StatelessWidget {
  const PaymentOptionTile({
    super.key,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OptionTile(
      selected: selected,
      onTap: onTap,
      children: [
        CheckMark(checked: selected, round: true),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.bodyBold),
              Text(description, style: AppTextStyles.xsMuted),
            ],
          ),
        ),
      ],
    );
  }
}
