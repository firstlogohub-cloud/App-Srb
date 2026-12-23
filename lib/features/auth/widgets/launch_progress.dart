import 'package:flutter/material.dart';

import '../../../common/widgets/app_spinner.dart';
import '../../../core/theme/app_dimensions.dart';
import 'srb_badge.dart';

class LaunchProgress extends StatelessWidget {
  const LaunchProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SrbBadge(),
        SizedBox(height: AppDimensions.g24),
        AppSpinner(dark: true),
      ],
    );
  }
}
