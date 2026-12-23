import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/hint_box.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/utils/formatters.dart';
import '../../../routing/app_navigator.dart';
import '../../../routing/app_routes.dart';
import '../state/activate_cubit.dart';
import '../widgets/activate_form.dart';
import '../widgets/auth_back_row.dart';
import '../widgets/auth_phone_title.dart';
import '../widgets/auth_scaffold.dart';

class ActivateScreen extends StatelessWidget {
  const ActivateScreen({super.key, required this.args});

  final ActivateArgs args;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocProvider(
      create: (context) => ActivateCubit(
        context.readStore,
        context.liveStrings,
        scannedCode: args.scannedCode,
        scanError: args.scanError,
      ),
      child: BlocListener<ActivateCubit, ActivateState>(
        listenWhen: (_, now) => now.salonId != null,
        listener: (context, state) => AppNavigator.replace(
          context,
          AppRoutes.linked,
          arguments: state.salonId,
        ),
        child: AuthScaffold(
          bottom: HintBox(t.actHint),
          children: [
            AuthBackRow(
              onBack: () => AppNavigator.replace(context, AppRoutes.unlinked),
            ),
            const SizedBox(height: 20),
            AuthPhoneTitle(
              title: t.actT,
              description: t.actD,
              phone: AppFormatters.phone(context.store.accountPhone),
            ),
            const SizedBox(height: 24),
            ActivateForm(
              onScan: () => AppNavigator.replace(context, AppRoutes.scan),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
