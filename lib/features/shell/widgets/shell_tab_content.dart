import 'package:flutter/material.dart';

import '../../../common/widgets/load_error_card.dart';
import '../../../common/widgets/slide_up_in.dart';
import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';
import '../../account/screens/account_tab.dart';
import '../../bookings/screens/bookings_tab.dart';
import '../../home/screens/home_tab.dart';
import '../../packages/screens/packages_tab.dart';
import 'loading_skeleton.dart';

class ShellTabContent extends StatelessWidget {
  const ShellTabContent({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final tab = store.tab;
    final error = store.loadError;
    if (store.loading) return const LoadingSkeleton();
    if (error != null && tab != AppTab.account) {
      return LoadErrorCard(error: error, onRetry: store.loadSalon);
    }
    return FadeIn(
      key: ValueKey(tab),
      child: switch (tab) {
        AppTab.home => const HomeTab(),
        AppTab.packages => const PackagesTab(),
        AppTab.bookings => const BookingsTab(),
        AppTab.account => const AccountTab(),
      },
    );
  }
}
