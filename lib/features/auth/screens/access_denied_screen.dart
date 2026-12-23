import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../widgets/auth_scaffold.dart';
import '../../../core/theme/app_dimensions.dart';

class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AuthScaffold(
      centered: true,
      children: [
        const Center(
          child: EmptyIcon(
            AppIcons.lock,
            background: AppColors.redBackground,
            color: AppColors.redText,
          ),
        ),
        const SizedBox(height: 16),
        Text(t.deniedT, textAlign: TextAlign.center, style: AppTextStyles.h1),
        const SizedBox(height: 8),
        Text(
          t.deniedD,
          textAlign: TextAlign.center,
          style: AppTextStyles.muted,
        ),
        const SizedBox(height: AppDimensions.g28),
        AppButton(
          label: t.backMine,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
