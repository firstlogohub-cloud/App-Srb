import 'package:flutter/material.dart';

import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/ltr_block_text.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';

class UnlinkedMessage extends StatelessWidget {
  const UnlinkedMessage({super.key, required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimensions.g16,
      children: [
        const EmptyIcon(AppIcons.unlink),
        Text(t.unlinkedT, style: AppTextStyles.h1),
        Text(t.unlinkedD, style: AppTextStyles.muted),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Row(
            spacing: AppDimensions.g12,
            children: [
              const AppIcon(AppIcons.mobile, color: AppColors.textMuted),
              Expanded(
                child: LtrBlockText(
                  AppFormatters.phone(phone),
                  style: AppTextStyles.bodyBold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
