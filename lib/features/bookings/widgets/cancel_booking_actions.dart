import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../state/cancel_booking_cubit.dart';

class CancelBookingActions extends StatelessWidget {
  const CancelBookingActions({super.key, required this.onKeep});

  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CancelBookingCubit>();
    final t = context.t;
    final hasPreview = cubit.state.preview != null;
    return Column(
      spacing: AppDimensions.g8,
      children: [
        if (!hasPreview && cubit.state.error != null)
          AppButton(label: t.retry, onPressed: cubit.load)
        else
          AppButton.danger(
            label: t.cxYes,
            loading: cubit.state.cancelling,
            onPressed: hasPreview ? cubit.cancel : null,
          ),
        AppButton.secondary(
          label: t.keep,
          onPressed: cubit.state.cancelling ? null : onKeep,
        ),
      ],
    );
  }
}
