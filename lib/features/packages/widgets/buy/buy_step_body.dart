import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/app_store.dart';
import '../../../../core/data/models/package_request.dart';
import '../../../../core/data/models/salon.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../routing/app_navigator.dart';
import '../../state/buy_package_cubit.dart';
import 'buy_payment_step.dart';
import 'buy_result_step.dart';
import 'buy_summary_step.dart';

class BuyStepBody extends StatelessWidget {
  const BuyStepBody({super.key, required this.plan});

  final Plan plan;

  void _bookNow(BuildContext context, int? serviceId) {
    final nav = Navigator.of(context);
    nav.pop();
    AppNavigator.openBooking(nav.context, preselectedServiceId: serviceId);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BuyPackageCubit>();
    final price = context.fmt.money(plan.price);
    switch (cubit.state.step) {
      case BuyStep.summary:
        return BuySummaryStep(
          plan: plan,
          payment: cubit.state.payment,
          onPayment: cubit.selectPayment,
        );
      case BuyStep.payment:
        return BuyPaymentStep(title: plan.name, price: price);
      case BuyStep.result:
        final order = cubit.state.order!;
        return BuyResultStep(
          paidOnline: order.status == PackageRequestStatus.done,
          reference: '${order.id}',
          requestText: context.t.reqSentD(
            a: context.fmt.money(order.price),
            s: context.store.salon?.name ?? '',
          ),
          onBook: () => _bookNow(context, plan.items.firstOrNull?.serviceId),
          onMyPackages: () => AppNavigator.showTab(
            context,
            AppTab.packages,
            packages: PackagesSegment.mine,
          ),
        );
    }
  }
}
