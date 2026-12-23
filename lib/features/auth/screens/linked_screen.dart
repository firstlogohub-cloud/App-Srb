import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../routing/app_navigator.dart';
import '../state/session_restore_cubit.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/linked_summary.dart';

class LinkedScreen extends StatelessWidget {
  const LinkedScreen({super.key, required this.salonId});

  final int salonId;

  void _onRestored(BuildContext context, SessionRestoreState state) {
    if (state.destination case final destination?) {
      AppNavigator.open(context, destination);
    } else if (state.error case final error?) {
      context.showToast(apiErrorText(context.readT, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final salon = context.store.salonOf(salonId);
    return BlocProvider(
      create: (context) => SessionRestoreCubit(context.readStore),
      child: BlocConsumer<SessionRestoreCubit, SessionRestoreState>(
        listener: _onRestored,
        builder: (context, state) => AuthScaffold(
          centered: true,
          children: [
            LinkedSummary(salon: salon),
            const SizedBox(height: AppDimensions.g32),
            AppButton(
              label: t.enterSalon,
              loading: state.busy,
              onPressed: context.read<SessionRestoreCubit>().restore,
            ),
          ],
        ),
      ),
    );
  }
}
