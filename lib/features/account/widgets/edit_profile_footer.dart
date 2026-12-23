import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/overlay_scaffold.dart';
import '../../../core/state/app_scope.dart';
import '../state/edit_profile_cubit.dart';

class EditProfileFooter extends StatelessWidget {
  const EditProfileFooter({super.key, required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<EditProfileCubit>();
    return OverlayFooter(
      children: [
        AppButton.secondary(
          label: t.cancel,
          expand: false,
          onPressed: onCancel,
        ),
        Expanded(
          child: AppButton(
            label: t.saveBtn,
            loading: cubit.state.busy,
            onPressed: cubit.save,
          ),
        ),
      ],
    );
  }
}
