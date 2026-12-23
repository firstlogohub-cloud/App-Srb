import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/app_tile.dart';
import '../../../core/config/dev_tools_config.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../dev_tools/widgets/dev_tools_sheet.dart';
import '../widgets/logout_sheet.dart';
import '../widgets/preferences_card.dart';
import '../widgets/profile_card.dart';
import '../widgets/salon_links_card.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(t.tAcc, style: AppTextStyles.h1),
        ),
        const ProfileCard(),
        const SalonLinksCard(),
        const PreferencesCard(),
        if (DevToolsConfig.enabled)
          AppTile(
            dashed: true,
            onTap: () => showDevToolsSheet(context),
            children: [
              const AppIcon(AppIcons.flask),
              Expanded(child: Text(t.tools, style: AppTextStyles.bodySemi)),
            ],
          ),
        AppButton.ghost(
          label: t.signOut,
          icon: AppIcons.logout,
          foreground: AppColors.danger,
          onPressed: () => showLogoutSheet(context),
        ),
        Text(
          t.srbBy,
          textAlign: TextAlign.center,
          style: AppTextStyles.xsMuted,
        ),
      ],
    );
  }
}
