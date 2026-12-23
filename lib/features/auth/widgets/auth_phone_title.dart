import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';

class AuthPhoneTitle extends StatelessWidget {
  const AuthPhoneTitle({
    super.key,
    required this.title,
    required this.description,
    required this.phone,
    this.action,
  });

  final String title;
  final String description;
  final String phone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimensions.g8,
      children: [
        Text(title, style: AppTextStyles.h1),
        Text.rich(
          TextSpan(
            style: AppTextStyles.muted,
            children: [
              TextSpan(text: '$description '),
              TextSpan(
                text: AppFormatters.ltr(phone),
                style: AppTextStyles.bodyBold.copyWith(color: AppColors.text),
              ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}
