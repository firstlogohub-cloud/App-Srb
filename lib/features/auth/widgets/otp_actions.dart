import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/hint_box.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../state/otp_cubit.dart';

class OtpActions extends StatelessWidget {
  const OtpActions({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<OtpCubit>();
    final validFor = cubit.state.validFor;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          if (validFor > 0)
            Text(
              '${t.codeValid} ${AppFormatters.countdown(validFor)}',
              textAlign: TextAlign.center,
              style: AppTextStyles.xsMuted,
            ),
          AppButton(
            label: t.verify,
            loading: cubit.state.verifying,
            onPressed: cubit.verify,
          ),
          HintBox(t.otpHint),
        ],
      ),
    );
  }
}
