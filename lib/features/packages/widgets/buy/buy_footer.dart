import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/overlay_scaffold.dart';
import '../../../../core/data/models/subscription.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/buy_package_cubit.dart';

class BuyFooter extends StatelessWidget {
  const BuyFooter({super.key, required this.price});

  final String price;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BuyPackageCubit>();
    final t = context.t;
    final label = switch (cubit.state.step) {
      BuyStep.summary =>
        cubit.state.payment == PaymentMethod.online ? t.toPay : t.sendReq,
      BuyStep.payment => t.sendReq,
      BuyStep.result => t.done,
    };
    return OverlayFooter(
      children: [
        Expanded(
          child: Text(price, style: AppTextStyles.price.copyWith(fontSize: 19)),
        ),
        AppButton(
          label: label,
          expand: false,
          minWidth: 150,
          loading: cubit.state.busy,
          onPressed: cubit.next,
        ),
      ],
    );
  }
}
