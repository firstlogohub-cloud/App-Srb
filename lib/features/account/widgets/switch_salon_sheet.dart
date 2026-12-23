import 'package:flutter/material.dart';

import '../../../common/widgets/app_sheet.dart';
import '../../../common/widgets/option_tile.dart';
import '../../../common/widgets/salon_logo.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_text_styles.dart';

void showSwitchSalonSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const SwitchSalonSheet());

class SwitchSalonSheet extends StatelessWidget {
  const SwitchSalonSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final nav = Navigator.of(context);

    void pick(int id) {
      final root = nav.context;
      nav.pop();
      if (id == root.readStore.salonId) return;
      root.readStore.enterSalon(id);
      root.showToast(
        root.readT.switchedTo(s: root.readStore.salon?.name ?? ''),
      );
    }

    return AppSheet(
      children: [
        Text(t.switchSalon, style: AppTextStyles.h2),
        for (final salon in store.salons)
          OptionTile(
            selected: salon.id == store.salonId,
            onTap: () => pick(salon.id),
            children: [
              SalonLogo(salon.name, url: salon.logoUrl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(salon.name, style: AppTextStyles.bodyBold),
                    Text(salon.area, style: AppTextStyles.xsMuted),
                  ],
                ),
              ),
              if (salon.id == store.salonId)
                const CheckMark(checked: true, round: true),
            ],
          ),
      ],
    );
  }
}
