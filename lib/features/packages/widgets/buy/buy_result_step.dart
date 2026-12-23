import 'package:flutter/material.dart';

import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/success_badge.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';

class BuyResultStep extends StatelessWidget {
  const BuyResultStep({
    super.key,
    required this.paidOnline,
    required this.reference,
    required this.requestText,
    required this.onBook,
    required this.onMyPackages,
  });

  final bool paidOnline;
  final String reference;
  final String requestText;
  final VoidCallback onBook;
  final VoidCallback onMyPackages;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Center(
            child: paidOnline
                ? const SuccessBadge()
                : const SuccessBadge.pending(),
          ),
          Text(
            paidOnline ? t.paidT : t.reqSentT,
            textAlign: TextAlign.center,
            style: AppTextStyles.h1,
          ),
          Text(
            paidOnline ? t.paidD : requestText,
            textAlign: TextAlign.center,
            style: AppTextStyles.muted,
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${paidOnline ? t.receipt : t.orderRef}: '),
                TextSpan(
                  text: AppFormatters.ltr(reference),
                  style: AppTextStyles.smallBold.copyWith(
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: AppTextStyles.smallMuted,
          ),
          if (paidOnline) ...[
            AppButton(label: t.bookFromPkg, onPressed: onBook),
            AppButton.ghost(label: t.toPkgs, onPressed: onMyPackages),
          ] else
            AppButton(label: t.toPkgs, onPressed: onMyPackages),
        ],
      ),
    );
  }
}
