import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../data/loyalty_models.dart';
import '../models/loyalty_value_text.dart';

class PointsCard extends StatelessWidget {
  const PointsCard({super.key, required this.salonName, this.account});

  final String salonName;
  final LoyaltyAccount? account;

  static String _tierLine(
    LoyaltyAccount? account,
    AppStrings t,
    AppFormatters fmt,
  ) {
    final next = account?.nextTier;
    final remaining = account?.progress?.remaining;
    return [
      ?account?.tier?.name,
      if (next != null && remaining != null)
        t.ptsToNext(n: fmt.points(remaining), tier: next.name),
    ].where((part) => part.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final tierLine = _tierLine(account, t, fmt);
    final rule = loyaltyRuleText(account, t, fmt);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.all(AppRadius.r24),
        boxShadow: AppShadows.pointsCard,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.all(AppRadius.r24),
        child: Stack(
          children: [
            const Positioned.fill(child: _Backdrop()),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.g20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimensions.g6,
                children: [
                  Text(
                    salonName,
                    style: AppTextStyles.small.copyWith(
                      color: AppColors.white(0.85),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: AppDimensions.g8,
                    children: [
                      Text(
                        fmt.points(account?.points),
                        style: AppTextStyles.pointsBalance,
                      ),
                      Text(
                        t.ptsUnit,
                        style: AppTextStyles.title16.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    loyaltyWorthText(account, t, fmt),
                    style: AppTextStyles.bodySemi.copyWith(color: Colors.white),
                  ),
                  if (rule.isNotEmpty)
                    Text(
                      rule,
                      style: AppTextStyles.xs.copyWith(
                        color: AppColors.white(0.8),
                      ),
                    ),
                  if (tierLine.isNotEmpty)
                    Text(
                      tierLine,
                      style: AppTextStyles.xs.copyWith(
                        color: AppColors.white(0.8),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(gradient: AppGradients.header)),
        DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.headerShine),
        ),
        PositionedDirectional(
          start: -80,
          bottom: -110,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white(0.06), width: 30),
            ),
          ),
        ),
      ],
    );
  }
}
