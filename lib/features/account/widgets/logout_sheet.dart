import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_sheet.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';

void showLogoutSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const LogoutSheet());

class LogoutSheet extends StatelessWidget {
  const LogoutSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final nav = Navigator.of(context);
    return AppSheet(
      children: [
        Text(t.logoutT, style: AppTextStyles.h2),
        Text(t.logoutD, style: AppTextStyles.smallMuted),
        Column(
          spacing: AppDimensions.g8,
          children: [
            AppButton.danger(
              label: t.signOut,
              onPressed: () {
                final root = nav.context;
                nav.pop();
                AppNavigator.logout(root);
              },
            ),
            AppButton.secondary(label: t.cancel, onPressed: nav.pop),
          ],
        ),
      ],
    );
  }
}
