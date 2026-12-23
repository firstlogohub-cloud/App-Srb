import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/utils/formatters.dart';
import '../../../routing/app_navigator.dart';
import '../state/otp_cubit.dart';
import '../widgets/auth_back_row.dart';
import '../widgets/auth_phone_title.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/edit_number_link.dart';
import '../widgets/otp_actions.dart';
import '../widgets/otp_code_form.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    void editNumber() => Navigator.of(context).pop();
    return BlocProvider(
      create: (context) => OtpCubit(context.readStore, context.liveStrings),
      child: MultiBlocListener(
        listeners: [
          BlocListener<OtpCubit, OtpState>(
            listenWhen: (before, now) =>
                before.destination != now.destination &&
                now.destination != null,
            listener: (context, state) =>
                AppNavigator.open(context, state.destination!),
          ),
          BlocListener<OtpCubit, OtpState>(
            listenWhen: (before, now) => before.resentCount != now.resentCount,
            listener: (context, _) => context.showToast(context.readT.resent),
          ),
        ],
        child: AuthScaffold(
          bottom: const OtpActions(),
          children: [
            AuthBackRow(onBack: editNumber),
            const SizedBox(height: 20),
            AuthPhoneTitle(
              title: t.otpT,
              description: t.otpD,
              phone: AppFormatters.maskedPhone(context.store.phone),
              action: EditNumberLink(onPressed: editNumber),
            ),
            const SizedBox(height: 24),
            const OtpCodeForm(),
          ],
        ),
      ),
    );
  }
}
