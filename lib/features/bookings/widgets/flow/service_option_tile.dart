import 'package:flutter/material.dart';

import '../../../../common/widgets/option_tile.dart';
import '../../../../core/theme/app_text_styles.dart';

class ServiceOptionTile extends StatelessWidget {
  const ServiceOptionTile({
    super.key,
    required this.name,
    required this.details,
    required this.selected,
    required this.trailing,
    required this.onTap,
  });

  final String name;
  final String details;
  final bool selected;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OptionTile(
      selected: selected,
      onTap: onTap,
      children: [
        CheckMark(checked: selected),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTextStyles.bodyBold),
              Text(details, style: AppTextStyles.xsMuted),
            ],
          ),
        ),
        trailing,
      ],
    );
  }
}
