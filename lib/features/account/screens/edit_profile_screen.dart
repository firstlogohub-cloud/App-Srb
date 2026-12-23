import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_icon_button.dart';
import '../../../common/widgets/overlay_scaffold.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_text_styles.dart';
import '../state/edit_profile_cubit.dart';
import '../widgets/edit_profile_footer.dart';
import '../widgets/edit_profile_form.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    void close() => Navigator.of(context).pop();
    return BlocProvider(
      create: (context) =>
          EditProfileCubit(context.readStore, context.liveStrings),
      child: BlocListener<EditProfileCubit, EditProfileState>(
        listenWhen: (before, now) =>
            before.status != now.status &&
            now.status == EditProfileStatus.saved,
        listener: (context, _) {
          context.showToast(context.readT.saved);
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
              Expanded(child: Text(t.myInfo, style: AppTextStyles.bodyBold)),
            ],
          ),
          body: const EditProfileForm(),
          footer: EditProfileFooter(onCancel: close),
        ),
      ),
    );
  }
}
