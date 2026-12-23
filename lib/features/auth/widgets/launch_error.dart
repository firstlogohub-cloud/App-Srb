import 'package:flutter/material.dart';

import '../../../common/widgets/link_button.dart';
import '../../../common/widgets/load_error_card.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routing/app_navigator.dart';

class LaunchError extends StatelessWidget {
  const LaunchError({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoadErrorCard(error: error, onRetry: onRetry),
        Center(
          child: LinkButton(
            label: context.t.signOut,
            color: AppColors.textMuted,
            onPressed: () => AppNavigator.logout(context),
          ),
        ),
      ],
    );
  }
}
