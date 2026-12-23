import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_icon_button.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/load_error_card.dart';
import '../../../common/widgets/note_box.dart';
import '../../../common/widgets/overlay_scaffold.dart';
import '../../../common/widgets/skeleton.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../state/loyalty_cubit.dart';
import '../widgets/loyalty_history.dart';
import '../widgets/points_card.dart';
import '../widgets/points_how_card.dart';

class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key, required this.linkId});

  final int linkId;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocProvider(
      create: (context) {
        final cubit = LoyaltyCubit(context.readStore, linkId);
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
            Expanded(child: Text(t.ptsTitle, style: AppTextStyles.bodyBold)),
          ],
        ),
        body: _LoyaltyBody(linkId: linkId),
      ),
    );
  }
}

class _LoyaltyBody extends StatelessWidget {
  const _LoyaltyBody({required this.linkId});

  final int linkId;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<LoyaltyCubit>();
    final state = cubit.state;
    if (state.loading) return const Skeleton(height: 170);
    final account = state.account;
    final error = state.error;
    if (account == null && error == null) return MutedMessageCard(t.loyaltyOff);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        PointsCard(
          salonName: context.store.salonOf(linkId)?.name ?? '',
          account: account,
        ),
        if (state.nextExpiry case final expiry?)
          NoteBox.text(
            t.ptsExp(d: context.fmt.dayMonth(expiry)),
            icon: AppIcons.clock,
          ),
        PointsHowCard(rewardsRatings: context.store.rewardsRatings(linkId)),
        if (error != null)
          LoadErrorCard(error: error, onRetry: () => unawaited(cubit.load()))
        else
          const LoyaltyHistory(),
      ],
    );
  }
}
