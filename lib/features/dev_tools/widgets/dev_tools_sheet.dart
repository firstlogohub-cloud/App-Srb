import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_sheet.dart';
import '../../../common/widgets/app_toggle.dart';
import '../../../core/config/dev_tools_config.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';

Future<void> showDevToolsSheet(BuildContext context) => DevToolsConfig.enabled
    ? showAppSheet<void>(context, (_) => const DevToolsSheet())
    : Future<void>.value();

class DevToolsSheet extends StatelessWidget {
  const DevToolsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final nav = Navigator.of(context);
    return AppSheet(
      children: [
        Text(t.tools, style: AppTextStyles.h2),
        Row(
          spacing: AppDimensions.g12,
          children: [
            Expanded(child: Text(t.simOff, style: AppTextStyles.smallSemi)),
            AppToggle(
              value: store.offline,
              label: t.simOff,
              onChanged: () => store.setOffline(!store.offline),
            ),
          ],
        ),
        if (store.salonId != null)
          AppButton.secondary(
            label: t.simDenied,
            onPressed: () {
              final root = nav.context;
              nav.pop();
              AppNavigator.openAccessDenied(root);
            },
          ),
      ],
    );
  }
}
