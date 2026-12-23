import 'package:flutter/material.dart';

import '../../../common/widgets/language_chip.dart';
import '../../../common/widgets/link_button.dart';
import '../../../core/config/dev_tools_config.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../dev_tools/widgets/dev_tools_sheet.dart';

class AuthTopBar extends StatelessWidget {
  const AuthTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppDimensions.tapTarget),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (!DevToolsConfig.enabled)
            const SizedBox.shrink()
          else
            LinkButton(
              label: context.t.tools,
              color: AppColors.brand,
              onPressed: () => showDevToolsSheet(context),
            ),
          const LanguageChip(),
        ],
      ),
    );
  }
}
