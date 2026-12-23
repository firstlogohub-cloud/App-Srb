import 'package:flutter/material.dart';

import '../../../core/l10n/api_error_text.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import '../../../routing/app_routes.dart';
import '../widgets/scan_actions.dart';
import '../widgets/scan_instructions.dart';
import '../widgets/scan_top_bar.dart';
import '../widgets/scan_viewfinder.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  void _backToActivate(
    BuildContext context, [
    ActivateArgs args = const ActivateArgs(),
  ]) => AppNavigator.replace(context, AppRoutes.activate, arguments: args);

  Future<void> _scan(BuildContext context) async {
    final t = context.readT;
    try {
      final code = await context.readStore.scanInvitation();
      if (context.mounted) {
        _backToActivate(context, ActivateArgs(scannedCode: code));
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        _backToActivate(context, ActivateArgs(scanError: apiErrorText(t, e)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scanBackground,
      body: DefaultTextStyle(
        style: AppTextStyles.body.copyWith(color: Colors.white),
        child: Column(
          children: [
            ScanTopBar(onClose: () => _backToActivate(context)),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppDimensions.g24,
                  children: [ScanViewfinder(), ScanInstructions()],
                ),
              ),
            ),
            ScanActions(
              onScan: () => _scan(context),
              onManual: () => _backToActivate(context),
            ),
          ],
        ),
      ),
    );
  }
}
