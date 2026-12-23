import 'package:flutter/material.dart';

import '../../../common/widgets/resume_listener.dart';
import '../../../core/data/app_store.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../routing/app_navigator.dart';
import '../../../routing/app_routes.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/unlinked_actions.dart';
import '../widgets/unlinked_message.dart';

class UnlinkedScreen extends StatelessWidget {
  const UnlinkedScreen({super.key});

  Future<void> _recheck(BuildContext context) async {
    final store = context.readStore;
    if (store.customer == null) return;
    try {
      final destination = await store.restoreSession();
      if (context.mounted && destination != SignInDestination.unlinked) {
        AppNavigator.open(context, destination);
      }
    } on ApiException {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = context.store.accountPhone;
    return ResumeListener(
      onResume: () => _recheck(context),
      child: AuthScaffold(
        bottom: UnlinkedActions(
          onHaveCode: () => AppNavigator.replace(context, AppRoutes.activate),
          onEditNumber: () => AppNavigator.signInWithNumber(
            context,
            context.readStore.accountPhone,
          ),
        ),
        children: [
          const AuthTopBar(),
          const SizedBox(height: AppDimensions.g40),
          UnlinkedMessage(phone: phone),
        ],
      ),
    );
  }
}
