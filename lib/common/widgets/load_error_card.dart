import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/l10n/api_error_text.dart';
import '../../core/network/api_exception.dart';
import '../../core/state/app_scope.dart';
import 'app_button.dart';
import 'empty_state.dart';

class LoadErrorCard extends StatelessWidget {
  const LoadErrorCard({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return EmptyStateCard(
      icon: error.kind == ApiFailureKind.connection
          ? AppIcons.wifiOff
          : AppIcons.alert,
      title: t.loadErrT,
      message: apiErrorText(t, error),
      action: AppButton(label: t.retry, onPressed: onRetry),
    );
  }
}
