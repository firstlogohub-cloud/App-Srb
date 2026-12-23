import 'package:flutter/material.dart';

import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'usage_bar.dart';

class PackageUsageItem {
  const PackageUsageItem({
    required this.name,
    required this.text,
    required this.fraction,
  });

  final String name;
  final String text;
  final double fraction;
}

class PackageUsageList extends StatelessWidget {
  const PackageUsageList({
    super.key,
    required this.items,
    this.showBars = true,
  });

  final List<PackageUsageItem> items;
  final bool showBars;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g8,
      children: [
        for (final it in items)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppDimensions.g4,
            children: [
              Row(
                children: [
                  Expanded(child: Text(it.name, style: AppTextStyles.small)),
                  Text(it.text, style: AppTextStyles.smallMuted),
                ],
              ),
              if (showBars) UsageBar(fraction: it.fraction),
            ],
          ),
      ],
    );
  }
}
