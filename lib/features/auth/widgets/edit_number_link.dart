import 'package:flutter/material.dart';

import '../../../common/widgets/link_button.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';

class EditNumberLink extends StatelessWidget {
  const EditNumberLink({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(
        Directionality.of(context) == TextDirection.rtl ? 4 : -4,
        0,
      ),
      child: LinkButton(
        label: context.t.editNum,
        icon: AppIcons.pencil,
        onPressed: onPressed,
      ),
    );
  }
}
