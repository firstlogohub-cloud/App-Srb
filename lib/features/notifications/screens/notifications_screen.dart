import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/app_icon_button.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/key_value_list.dart';
import '../../../common/widgets/load_error_card.dart';
import '../../../common/widgets/overlay_scaffold.dart';
import '../../../common/widgets/skeleton.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import '../../bookings/widgets/booking_details_sheet.dart';
import '../data/notification_models.dart';
import '../state/notifications_cubit.dart';
import '../widgets/notification_row.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocProvider(
      create: (context) {
        final cubit = NotificationsCubit(context.readStore);
        unawaited(cubit.load());
        return cubit;
      },
      child: OverlayScaffold(
        topBar: OverlayTopBar(
          children: [
            AppIconButton(
              icon: AppIcons.back,
              flipInRtl: true,
              tooltip: t.back,
              onPressed: () => Navigator.of(context).pop(),
            ),
            Expanded(child: Text(t.notifsT, style: AppTextStyles.bodyBold)),
          ],
        ),
        body: const _NotificationsBody(),
      ),
    );
  }
}

class _NotificationsBody extends StatelessWidget {
  const _NotificationsBody();

  void _open(BuildContext context, AppNotification item) {
    final store = context.readStore;
    final link = item.linkId;
    if (link != null && link != store.salonId) store.enterSalon(link);
    if (item.kind.isBooking && item.ref.isNotEmpty) {
      showBookingDetailsSheet(context, item.ref);
    } else if (item.kind.isPackage) {
      AppNavigator.showTab(
        context,
        AppTab.packages,
        packages: PackagesSegment.mine,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<NotificationsCubit>();
    final state = cubit.state;
    if (state.loading) return const Skeleton(height: 220);
    final error = state.error;
    if (state.items.isEmpty) {
      if (error != null) {
        return LoadErrorCard(error: error, onRetry: cubit.load);
      }
      return MutedMessageCard(t.notifsEmpty);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g12,
      children: [
        AppCard(
          child: DividedColumn(
            children: [
              for (final item in state.items)
                NotificationRow(item: item, onTap: () => _open(context, item)),
            ],
          ),
        ),
        if (error != null)
          LoadErrorCard(error: error, onRetry: cubit.loadMore)
        else if (state.nextBeforeId != null)
          AppButton.secondary(
            label: t.ptsMore,
            onPressed: state.loadingMore ? null : cubit.loadMore,
          ),
      ],
    );
  }
}
