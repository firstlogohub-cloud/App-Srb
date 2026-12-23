import 'package:flutter/material.dart';

import '../../../common/widgets/link_button.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';

class OtpResend extends StatelessWidget {
  const OtpResend({
    super.key,
    required this.secondsLeft,
    required this.onResend,
  });

  final int secondsLeft;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppDimensions.tapTarget),
      child: Center(
        child: secondsLeft == 0
            ? LinkButton(label: t.resend, onPressed: onResend)
            : Text(
                '${t.resendIn} ${AppFormatters.countdown(secondsLeft)}',
                style: AppTextStyles.smallMuted,
              ),
      ),
    );
  }
}
