import 'package:flutter/material.dart';

import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/key_value_list.dart';
import '../../../common/widgets/list_row.dart';
import '../../../common/widgets/salon_logo.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../loyalty/widgets/points_row.dart';
import 'contact_salon_sheet.dart';
import 'switch_salon_sheet.dart';

class SalonLinksCard extends StatelessWidget {
  const SalonLinksCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final salon = store.salon!;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 18),
      child: DividedColumn(
        children: [
          ListRow(
            leading: SalonLogo(
              salon.name,
              url: salon.logoUrl,
              size: 40,
              radius: AppRadius.r12,
            ),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.mySalon, style: AppTextStyles.label),
                Text(salon.name, style: AppTextStyles.smallBold),
              ],
            ),
          ),
          if (store.isMultiSalon)
            ListRow.action(
              icon: AppIcons.swap,
              label: t.switchSalon,
              onTap: () => showSwitchSalonSheet(context),
            ),
          if (store.showsLoyalty) const PointsRow(),
          ListRow.action(
            icon: AppIcons.chat,
            label: t.contact,
            onTap: () => showContactSalonSheet(context),
          ),
        ],
      ),
    );
  }
}
