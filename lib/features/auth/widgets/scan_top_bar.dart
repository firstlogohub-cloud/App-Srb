import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon_button.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';

class ScanTopBar extends StatelessWidget {
  const ScanTopBar({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: EdgeInsets.fromLTRB(
        12,
        12 + MediaQuery.paddingOf(context).top,
        12,
        12,
      ),
      alignment: AlignmentDirectional.centerStart,
      child: AppIconButton(
        icon: AppIcons.close,
        color: Colors.white,
        tooltip: context.t.close,
        onPressed: onClose,
      ),
    );
  }
}
