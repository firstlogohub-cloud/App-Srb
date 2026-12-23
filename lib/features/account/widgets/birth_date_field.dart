import 'dart:async';

import 'package:flutter/material.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/tappable.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';

class BirthDateField extends StatelessWidget {
  const BirthDateField({
    super.key,
    required this.value,
    required this.onPicked,
  });

  static final firstDate = DateTime(1925, 1, 2);
  static const minimumAge = 10;

  final DateTime? value;
  final ValueChanged<DateTime> onPicked;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final lastDate = DateTime(now.year - minimumAge, now.month, now.day);
    final initial = value ?? DateTime(now.year - 25, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(lastDate) ? lastDate : initial,
      firstDate: firstDate,
      lastDate: lastDate,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final date = value;
    return Tappable(
      onTap: () => unawaited(_pick(context)),
      semanticLabel: t.birthL,
      child: Container(
        height: AppDimensions.fieldHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.g14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.borderStrong, width: 1.5),
          borderRadius: AppRadius.all(AppRadius.r16),
        ),
        child: Row(
          spacing: AppDimensions.g12,
          children: [
            Expanded(
              child: Text(
                date == null ? t.birthPick : context.fmt.shortDate(date),
                style: date == null
                    ? AppTextStyles.body.copyWith(color: AppColors.textMuted)
                    : AppTextStyles.body,
              ),
            ),
            const AppIcon(AppIcons.calendar, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
