import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_icon.dart';

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.items,
    required this.value,
    required this.hint,
    required this.onChanged,
  });

  final List<(T, String)> items;
  final T? value;
  final String hint;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimensions.fieldHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.g14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderStrong, width: 1.5),
        borderRadius: AppRadius.all(AppRadius.r16),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: items.any((item) => item.$1 == value) ? value : null,
          isExpanded: true,
          menuMaxHeight: 360,
          borderRadius: AppRadius.all(AppRadius.r16),
          dropdownColor: AppColors.surface,
          icon: const AppIcon(AppIcons.chevronDown, color: AppColors.textMuted),
          hint: Text(
            hint,
            style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
          ),
          style: AppTextStyles.body,
          items: [
            for (final (id, label) in items)
              DropdownMenuItem<T>(value: id, child: Text(label)),
          ],
          onChanged: (picked) {
            if (picked != null) onChanged(picked);
          },
        ),
      ),
    );
  }
}
