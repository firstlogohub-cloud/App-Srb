import 'package:flutter/material.dart';

import '../../../../common/widgets/app_icon_button.dart';
import '../../../../common/widgets/overlay_scaffold.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_text_styles.dart';

class BuyTopBar extends StatelessWidget {
  const BuyTopBar({super.key, this.title, required this.onBack});

  final String? title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return OverlayTopBar(
      children: [
        AppIconButton(
          icon: AppIcons.back,
          flipInRtl: true,
          tooltip: context.t.back,
          onPressed: onBack,
        ),
        if (title case final title?)
          Expanded(child: Text(title, style: AppTextStyles.bodyBold)),
      ],
    );
  }
}
