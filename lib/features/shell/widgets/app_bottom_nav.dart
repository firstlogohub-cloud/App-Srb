import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/tappable.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final items = [
      (AppTab.home, AppIcons.home, t.tHome),
      (AppTab.packages, AppIcons.ticketDashed, t.tPkgs),
      (AppTab.bookings, AppIcons.calendar, t.tBks),
      (AppTab.account, AppIcons.user, t.tAcc),
    ];
    return Container(
      padding: EdgeInsets.fromLTRB(8, 6, 8, bottom > 14 ? bottom : 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: Row(
        children: [
          for (final (tab, icon, label) in items)
            Expanded(
              child: _NavItem(
                icon: icon,
                label: label,
                selected: store.tab == tab,
                onTap: () => store.setTab(tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.text;
    return Semantics(
      selected: selected,
      child: Tappable(
        onTap: onTap,
        semanticLabel: label,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 56,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.accentSoft
                        : AppColors.accentSoft.withValues(alpha: 0),
                    borderRadius: AppRadius.all(AppRadius.r15),
                  ),
                  child: AppIcon(icon, color: color),
                ),
                Text(
                  label,
                  style: AppTextStyles.navLabel.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
