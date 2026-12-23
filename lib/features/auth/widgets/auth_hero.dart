import 'package:flutter/material.dart';

import '../../../common/widgets/language_chip.dart';
import '../../../common/widgets/link_button.dart';
import '../../../core/config/dev_tools_config.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../dev_tools/widgets/dev_tools_sheet.dart';

class AuthHero extends StatelessWidget {
  const AuthHero({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: AppRadius.bottom(AppRadius.r36),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -90,
            top: -80,
            child: Container(
              width: 344,
              height: 344,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white(0.06), width: 42),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, top > 16 ? top : 16, 24, 34),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimensions.g20,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.tapTarget,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (!DevToolsConfig.enabled)
                        const SizedBox.shrink()
                      else
                        LinkButton(
                          label: t.tools,
                          icon: AppIcons.flask,
                          color: Colors.white,
                          onPressed: () => showDevToolsSheet(context),
                        ),
                      const LanguageChip(onHero: true),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Image.asset(
                    AppAssets.srbLogo,
                    width: 132,
                    semanticLabel: 'SRB APP',
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppDimensions.g4,
                  children: [
                    Text(t.welcomeT, style: AppTextStyles.h1Hero),
                    Text(
                      t.welcomeD,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white(0.85),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
