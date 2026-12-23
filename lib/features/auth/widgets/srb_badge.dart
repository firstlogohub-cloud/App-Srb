import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_radius.dart';

class SrbBadge extends StatelessWidget {
  const SrbBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: AppRadius.all(AppRadius.r10),
      ),
      child: Image.asset(AppAssets.srbLogo, height: 17, semanticLabel: 'SRB'),
    );
  }
}
