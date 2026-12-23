import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import '../../account/widgets/switch_salon_sheet.dart';
import 'header_backdrop.dart';
import 'header_bell_button.dart';
import 'header_book_button.dart';
import 'header_salon_row.dart';
import 'header_stats.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.isHome});

  final bool isHome;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final salon = store.salon!;
    final top = MediaQuery.paddingOf(context).top;
    final radius = AppRadius.bottom(isHome ? AppRadius.r34 : AppRadius.r30);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.header,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            const Positioned.fill(child: HeaderBackdrop()),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                top > 12 ? top : 12,
                20,
                isHome ? 20 : 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeaderSalonRow(
                    name: salon.name,
                    logoUrl: salon.logoUrl,
                    area: salon.area,
                    canSwitch: store.isMultiSalon,
                    onSwitch: () => showSwitchSalonSheet(context),
                    trailing: HeaderBellButton(
                      unread: store.unreadNotifications,
                      label: context.t.notifsT,
                      onPressed: () => AppNavigator.openNotifications(context),
                    ),
                  ),
                  if (isHome) const _HomeHeaderContent(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeaderContent extends StatelessWidget {
  const _HomeHeaderContent();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final store = context.store;
    final now = DateTime.now();
    final active = store.activeSubscriptions();
    final upcoming = store.upcomingBookings();
    final firstName = (store.customer?.name ?? '').split(' ').first;
    final greet =
        (now.hour < 12 ? t.morning : t.evening) +
        (firstName.isNotEmpty ? '${fmt.listSeparator}$firstName' : '');
    final stats = [
      (
        active.isNotEmpty ? '${active.fold(0, (a, s) => a + s.left)}' : '—',
        t.hsVisits,
      ),
      (upcoming.isNotEmpty ? fmt.dayMonth(upcoming.first.at) : '—', t.hsNext),
      (active.isNotEmpty ? '${active.first.daysLeft ?? '—'}' : '—', t.hsDays),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimensions.g4,
          children: [
            Row(
              spacing: AppDimensions.g6,
              children: [
                AppIcon(
                  AppIcons.calendar,
                  size: AppDimensions.iconTiny,
                  color: AppTextStyles.headerDate.color,
                ),
                Text(fmt.longDate(now), style: AppTextStyles.headerDate),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(greet, style: AppTextStyles.headerGreet),
            ),
          ],
        ),
        if (active.isNotEmpty || upcoming.isNotEmpty) ...[
          const SizedBox(height: 16),
          HeaderStats(stats: stats),
        ],
        const SizedBox(height: 14),
        HeaderBookButton(
          label: t.bookNow,
          onPressed: () => AppNavigator.openBooking(context),
        ),
      ],
    );
  }
}

bool headerIsHome(AppStore store) =>
    store.tab == AppTab.home && !store.loading && store.loadError == null;
