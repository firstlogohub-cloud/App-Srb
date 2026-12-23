import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import 'app_icon.dart';
import 'tappable.dart';

class CheckMark extends StatelessWidget {
  const CheckMark({super.key, required this.checked, this.round = false});

  final bool checked;
  final bool round;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.check,
      height: AppDimensions.check,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: checked ? AppColors.accent : AppColors.surface,
        border: Border.all(
          color: checked ? AppColors.accent : AppColors.checkBorder,
          width: 1.5,
        ),
        borderRadius: round ? null : AppRadius.all(AppRadius.r8),
        shape: round ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: checked
          ? const AppIcon.small(AppIcons.check, color: Colors.white)
          : null,
    );
  }
}

class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.selected,
    required this.onTap,
    required this.children,
  });

  final bool selected;
  final VoidCallback onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Tappable(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.optionMinHeight,
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.g12,
            horizontal: AppDimensions.g14,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.accentSoft : AppColors.surface,
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.borderSoft,
              width: 1.5,
            ),
            borderRadius: AppRadius.all(AppRadius.r18),
          ),
          child: Row(spacing: AppDimensions.g12, children: children),
        ),
      ),
    );
  }
}
