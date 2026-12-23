import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';

class UnlinkedActions extends StatelessWidget {
  const UnlinkedActions({
    super.key,
    required this.onHaveCode,
    required this.onEditNumber,
  });

  final VoidCallback onHaveCode;
  final VoidCallback onEditNumber;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          AppButton(label: t.haveCode, onPressed: onHaveCode),
          AppButton.secondary(label: t.editNum, onPressed: onEditNumber),
        ],
      ),
    );
  }
}
