import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/error_text.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../state/phone_cubit.dart';
import 'phone_field.dart';

class PhoneForm extends StatelessWidget {
  const PhoneForm({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PhoneCubit>();
    final t = context.t;
    final error = cubit.state.errorText(t);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Text(t.phoneL, style: AppTextStyles.label),
          PhoneField(
            controller: cubit.input,
            hasError: error != null,
            onChanged: (_) => cubit.clearError(),
            onSubmitted: cubit.send,
          ),
          if (error != null) ErrorText(error, withIcon: true),
          Text(t.phoneHelp, style: AppTextStyles.smallMuted),
          Padding(
            padding: const EdgeInsets.only(top: AppDimensions.g8),
            child: AppButton(
              label: t.sendOtp,
              loading: cubit.state.sending,
              onPressed: cubit.send,
            ),
          ),
        ],
      ),
    );
  }
}
