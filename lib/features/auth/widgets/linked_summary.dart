import 'package:flutter/material.dart';

import '../../../common/widgets/app_tile.dart';
import '../../../common/widgets/salon_logo.dart';
import '../../../common/widgets/success_badge.dart';
import '../../../core/data/models/salon.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class LinkedSummary extends StatelessWidget {
  const LinkedSummary({super.key, required this.salon});

  final Salon? salon;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      spacing: AppDimensions.g16,
      children: [
        const SuccessBadge(),
        Text(t.linkedT, textAlign: TextAlign.center, style: AppTextStyles.h1),
        Text(
          t.linkedD,
          textAlign: TextAlign.center,
          style: AppTextStyles.muted,
        ),
        AppTile(
          children: [
            SalonLogo(salon?.name ?? '', url: salon?.logoUrl ?? ''),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(salon?.name ?? '', style: AppTextStyles.bodyBold),
                  Text(salon?.area ?? '', style: AppTextStyles.smallMuted),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
