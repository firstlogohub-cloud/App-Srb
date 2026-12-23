import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/state/app_scope.dart';
import '../../../routing/app_navigator.dart';
import '../state/session_restore_cubit.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/launch_error.dart';
import '../widgets/launch_progress.dart';

class LaunchScreen extends StatelessWidget {
  const LaunchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SessionRestoreCubit(context.readStore)..restore(),
      child: BlocConsumer<SessionRestoreCubit, SessionRestoreState>(
        listenWhen: (_, now) => now.destination != null,
        listener: (context, state) =>
            AppNavigator.open(context, state.destination!),
        builder: (context, state) => AuthScaffold(
          centered: true,
          children: [
            if (state.error case final error?)
              LaunchError(
                error: error,
                onRetry: context.read<SessionRestoreCubit>().restore,
              )
            else
              const LaunchProgress(),
          ],
        ),
      ),
    );
  }
}
