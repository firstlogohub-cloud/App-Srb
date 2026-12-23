import 'package:flutter/material.dart';

import '../../../common/widgets/resource_error.dart';
import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/data/app_store.dart';
import '../../../core/data/models/subscription.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../routing/app_navigator.dart';
import '../models/package_view.dart';
import 'my_package_card.dart';
import 'package_details_sheet.dart';

class MyPackagesList extends StatelessWidget {
  const MyPackagesList({super.key});

  static const _order = {
    SubscriptionState.active: 0,
    SubscriptionState.confirmed: 0,
    SubscriptionState.pending: 1,
    SubscriptionState.unknown: 1,
    SubscriptionState.rejected: 1,
    SubscriptionState.done: 2,
    SubscriptionState.expired: 3,
    SubscriptionState.cancelled: 4,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final store = context.store;
    final subs = store.subscriptions()
      ..sort((a, b) => _order[a.state]!.compareTo(_order[b.state]!));
    final failed = [
      SalonResource.packages,
      SalonResource.requests,
    ].where((r) => store.resourceError(r) != null).firstOrNull;
    if (failed != null && subs.isEmpty) {
      return ResourceError(failed, hasData: false);
    }
    if (subs.isEmpty) {
      return EmptyStateCard(
        icon: AppIcons.ticket,
        title: t.noPkgsT,
        message: t.noPkgsD,
        action: AppButton(
          label: t.browsePkgs,
          onPressed: () => store.setPackagesSegment(PackagesSegment.shop),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g12,
      children: [
        if (failed != null) ResourceError(failed, hasData: true),
        for (final s in subs)
          Builder(
            builder: (context) {
              final view = PackageView.of(s, t, context.fmt);
              return MyPackageCard(
                package: view,
                onDetails: () => showPackageDetailsSheet(context, s.id),
                onBook: () => AppNavigator.openBooking(
                  context,
                  preselectedServiceId: view.firstAvailableServiceId,
                ),
              );
            },
          ),
      ],
    );
  }
}
