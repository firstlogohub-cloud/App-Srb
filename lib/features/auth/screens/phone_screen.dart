import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/state/app_scope.dart';
import '../../../routing/app_navigator.dart';
import '../../../routing/app_routes.dart';
import '../state/phone_cubit.dart';
import '../widgets/auth_hero.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/phone_form.dart';

class PhoneScreen extends StatelessWidget {
  const PhoneScreen({super.key});

  void _onStatus(BuildContext context, PhoneState state) {
    switch (state.status) {
      case PhoneStatus.sent:
        Navigator.of(context).pushNamed(AppRoutes.otp);
      case PhoneStatus.notRegistered:
        AppNavigator.replace(context, AppRoutes.unlinked);
      case PhoneStatus.editing || PhoneStatus.sending:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PhoneCubit(context.readStore),
      child: BlocListener<PhoneCubit, PhoneState>(
        listenWhen: (before, now) => before.status != now.status,
        listener: _onStatus,
        child: const AuthScaffold(
          padded: false,
          children: [AuthHero(), PhoneForm()],
        ),
      ),
    );
  }
}
