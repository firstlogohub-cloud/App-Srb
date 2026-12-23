import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/empty_state.dart';
import '../../../common/widgets/note_box.dart';
import '../../../common/widgets/overlay_scaffold.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../state/buy_package_cubit.dart';
import '../widgets/buy/buy_footer.dart';
import '../widgets/buy/buy_step_body.dart';
import '../widgets/buy/buy_top_bar.dart';

class BuyPackageScreen extends StatelessWidget {
  const BuyPackageScreen({super.key, required this.planId});

  final int planId;

  void _back(BuildContext context) {
    if (context.read<BuyPackageCubit>().back()) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.store.catalog?.plan(planId);
    if (plan == null) {
      return OverlayScaffold(
        topBar: BuyTopBar(onBack: () => Navigator.of(context).pop()),
        body: MutedMessageCard(context.t.noPlans),
      );
    }
    final price = context.fmt.money(plan.price);
    return BlocProvider(
      create: (context) =>
          BuyPackageCubit(context.readStore, context.liveStrings, planId),
      child: BlocBuilder<BuyPackageCubit, BuyPackageState>(
        builder: (context, state) => PopScope(
          canPop: state.canPop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back(context);
          },
          child: OverlayScaffold(
            topBar: BuyTopBar(title: plan.name, onBack: () => _back(context)),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppDimensions.g16,
              children: [
                BuyStepBody(plan: plan),
                if (state.error case final error?) NoteBox.text(error),
              ],
            ),
            footer: state.step == BuyStep.result
                ? null
                : BuyFooter(price: price),
          ),
        ),
      ),
    );
  }
}
