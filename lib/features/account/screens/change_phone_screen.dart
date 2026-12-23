import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_icon_button.dart';
import '../../../common/widgets/error_text.dart';
import '../../../common/widgets/link_button.dart';
import '../../../common/widgets/overlay_scaffold.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/widgets/code_boxes_input.dart';
import '../../auth/widgets/phone_field.dart';
import '../state/change_phone_cubit.dart';

class ChangePhoneScreen extends StatelessWidget {
  const ChangePhoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    void close() => Navigator.of(context).pop();
    return BlocProvider(
      create: (context) =>
          ChangePhoneCubit(context.readStore, context.liveStrings),
      child: BlocListener<ChangePhoneCubit, ChangePhoneState>(
        listenWhen: (before, now) =>
            before.step != now.step && now.step == ChangePhoneStep.done,
        listener: (context, _) {
          context.showToast(context.readT.phoneChanged);
          Navigator.of(context).pop();
        },
        child: OverlayScaffold(
          topBar: OverlayTopBar(
            children: [
              AppIconButton(
                icon: AppIcons.close,
                tooltip: t.close,
                onPressed: close,
              ),
              Expanded(
                child: Text(t.changePhoneT, style: AppTextStyles.bodyBold),
              ),
            ],
          ),
          body: const _ChangePhoneBody(),
          footer: const _ChangePhoneFooter(),
        ),
      ),
    );
  }
}

class _ChangePhoneBody extends StatelessWidget {
  const _ChangePhoneBody();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<ChangePhoneCubit>();
    final state = cubit.state;
    final error = state.error;
    final number = state.number;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        if (number == null || state.step == ChangePhoneStep.number) ...[
          Text(t.changePhoneD, style: AppTextStyles.muted),
          Text(t.newPhoneL, style: AppTextStyles.label),
          PhoneField(
            controller: cubit.input,
            hasError: error != null,
            onChanged: (_) => cubit.clearError(),
            onSubmitted: () => unawaited(cubit.sendCode()),
          ),
        ] else ...[
          Text(
            t.codeSentTo(
              p: AppFormatters.ltr(AppFormatters.phone(number.stored)),
            ),
            style: AppTextStyles.muted,
          ),
          CodeBoxesInput(
            controller: cubit.code,
            length: ChangePhoneCubit.codeLength,
            hasError: error != null,
            onChanged: (_) => cubit.clearError(),
            semanticLabel: t.otpT,
          ),
          Center(
            child: LinkButton(label: t.editNum, onPressed: cubit.editNumber),
          ),
        ],
        if (error != null) ErrorText(error),
      ],
    );
  }
}

class _ChangePhoneFooter extends StatelessWidget {
  const _ChangePhoneFooter();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<ChangePhoneCubit>();
    final onCode = cubit.state.step == ChangePhoneStep.code;
    return OverlayFooter(
      children: [
        Expanded(
          child: AppButton(
            label: onCode ? t.confirmPhone : t.sendCode,
            loading: cubit.state.busy,
            onPressed: onCode ? cubit.confirm : cubit.sendCode,
          ),
        ),
      ],
    );
  }
}
