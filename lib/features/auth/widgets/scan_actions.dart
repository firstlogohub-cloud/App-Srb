import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';

class ScanActions extends StatelessWidget {
  const ScanActions({super.key, required this.onScan, required this.onManual});

  final VoidCallback onScan;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        28 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        spacing: AppDimensions.g12,
        children: [
          AppButton(
            label: t.scanSim,
            background: Colors.white,
            foreground: AppColors.text,
            onPressed: onScan,
          ),
          AppButton(
            label: t.manual,
            background: AppColors.white(0.12),
            foreground: Colors.white,
            onPressed: onManual,
          ),
        ],
      ),
    );
  }
}
