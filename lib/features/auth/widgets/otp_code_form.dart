import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/error_text.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../state/otp_cubit.dart';
import 'code_boxes_input.dart';
import 'otp_resend.dart';

class OtpCodeForm extends StatelessWidget {
  const OtpCodeForm({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<OtpCubit>();
    final error = cubit.state.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g12,
      children: [
        CodeBoxesInput(
          controller: cubit.code,
          length: OtpCubit.codeLength,
          hasError: error != null,
          onChanged: (_) => cubit.codeChanged(),
          semanticLabel: context.t.otpT,
        ),
        if (error != null) ErrorText(error, centered: true),
        OtpResend(secondsLeft: cubit.state.resendIn, onResend: cubit.resend),
      ],
    );
  }
}
