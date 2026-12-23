import 'dart:async';

import 'package:flutter/material.dart';

import '../../../common/widgets/resume_listener.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_header.dart';
import '../widgets/booking_updates.dart';
import '../widgets/shell_tab_content.dart';

class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    final error = await context.readStore.refresh();
    if (error == null || !context.mounted) return;
    context.showToast(apiErrorText(context.readT, error));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return ResumeListener(
      onResume: () => unawaited(context.readStore.refresh()),
      child: BookingUpdates(
        tab: store.tab,
        child: store.salon == null
            ? const Scaffold(backgroundColor: AppColors.background)
            : Scaffold(
                backgroundColor: AppColors.background,
                body: Column(
                  verticalDirection: VerticalDirection.up,
                  children: [
                    const AppBottomNav(),
                    Expanded(
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        removeBottom: true,
                        child: RefreshIndicator(
                          onRefresh: () => _refresh(context),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            key: ValueKey(
                              '${store.salonId}-${store.tab.name}-${store.packagesSegment.name}-${store.bookingsSegment.name}-${store.loading}',
                            ),
                            padding: AppDimensions.pagePadding,
                            child: const ShellTabContent(),
                          ),
                        ),
                      ),
                    ),
                    AppHeader(isHome: headerIsHome(store)),
                  ],
                ),
              ),
      ),
    );
  }
}
