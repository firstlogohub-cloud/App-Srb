import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon_button.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';

class AuthBackRow extends StatelessWidget {
  const AuthBackRow({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppDimensions.tapTarget),
      alignment: AlignmentDirectional.centerStart,
      child: Transform.translate(
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? 10 : -10,
          0,
        ),
        child: AppIconButton(
          icon: AppIcons.back,
          flipInRtl: true,
          tooltip: context.t.back,
          onPressed: onBack,
        ),
      ),
    );
  }
}
