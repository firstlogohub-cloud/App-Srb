import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/avatar.dart';
import '../../../common/widgets/key_value_list.dart';
import '../../../core/constants/cities.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../routing/app_navigator.dart';
import '../../../common/widgets/ltr_block_text.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final customer = store.customer;
    final saved = customer?.name ?? '';
    final email = customer?.email ?? '';
    final city = Cities.nameOf(customer?.city ?? '')?.of(context.isArabic);
    final birth = customer?.birthDate;
    final name = saved.isNotEmpty ? saved : t.customerFallback;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Row(
            spacing: AppDimensions.g12,
            children: [
              Avatar(
                size: AppDimensions.avatarLarge,
                fontSize: 20,
                background: AppColors.accentSoft,
                foreground: AppColors.accent,
                child: Text(name.characters.first),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTextStyles.title17),
                    LtrBlockText(
                      AppFormatters.phone(store.customer?.phone ?? ''),
                      style: AppTextStyles.smallMuted,
                    ),
                  ],
                ),
              ),
              AppButton.secondary(
                label: t.edit,
                small: true,
                expand: false,
                onPressed: () => AppNavigator.openEditProfile(context),
              ),
            ],
          ),
          DividedColumn(
            children: [
              KeyValueRow(
                label: t.emailL,
                value: email.isEmpty ? t.notSet : email,
                ltrValue: email.isNotEmpty,
              ),
              KeyValueRow(
                label: t.countryL,
                value: Cities.country.of(context.isArabic),
              ),
              KeyValueRow(label: t.cityL, value: city ?? t.notSet),
              KeyValueRow(
                label: t.birthL,
                value: birth == null ? t.notSet : context.fmt.shortDate(birth),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
