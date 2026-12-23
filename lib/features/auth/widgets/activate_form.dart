import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/error_text.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../state/activate_cubit.dart';
import 'code_boxes_input.dart';
import 'or_divider.dart';

class ActivateForm extends StatelessWidget {
  const ActivateForm({super.key, required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ActivateCubit>();
    final t = context.t;
    final error = cubit.state.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g12,
      children: [
        CodeBoxesInput(
          controller: cubit.code,
          length: ActivateCubit.codeLength,
          hasError: error != null,
          onChanged: (_) => cubit.clearError(),
          semanticLabel: t.actT,
        ),
        if (error != null) ErrorText(error, withIcon: true),
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.g4),
          child: AppButton(
            label: t.actBtn,
            loading: cubit.state.busy,
            onPressed: cubit.activate,
          ),
        ),
        OrDivider(label: t.or),
        AppButton.secondary(
          label: t.scanQr,
          icon: AppIcons.qr,
          onPressed: onScan,
        ),
      ],
    );
  }
}
