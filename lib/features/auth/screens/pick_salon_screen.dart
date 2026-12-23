import 'package:flutter/material.dart';

import '../../../common/widgets/language_chip.dart';
import '../../../common/widgets/link_button.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import '../models/salon_choice.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/salon_choice_tile.dart';
import '../widgets/srb_badge.dart';

class PickSalonScreen extends StatelessWidget {
  const PickSalonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final store = context.store;
    final customer = store.customer;
    final firstName = (customer?.name ?? '').split(' ').first;
    final hello = t.hello + (firstName.isNotEmpty ? ' $firstName' : '');

    return AuthScaffold(
      bottom: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Center(
          child: LinkButton(
            label: t.signOut,
            color: AppColors.textMuted,
            onPressed: () => AppNavigator.logout(context),
          ),
        ),
      ),
      children: [
        const SizedBox(
          height: AppDimensions.tapTarget,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [SrbBadge(), LanguageChip()],
          ),
        ),
        const SizedBox(height: AppDimensions.g28),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimensions.g8,
          children: [
            Text(hello, style: AppTextStyles.h1),
            Text(
              store.isMultiSalon ? t.pickD : t.pickOneD,
              style: AppTextStyles.muted,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Column(
          spacing: AppDimensions.g12,
          children: [
            for (final salon in store.salons)
              SalonChoiceTile(
                name: salon.name,
                logoUrl: salon.logoUrl,
                area: salon.area,
                line: salonChoiceLine(store, salon.id, t, fmt),
                onTap: () => AppNavigator.enterSalon(context, salon.id),
              ),
          ],
        ),
      ],
    );
  }
}
