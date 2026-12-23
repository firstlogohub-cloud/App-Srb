import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import 'tappable.dart';

class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.g4),
      decoration: BoxDecoration(
        color: AppColors.segmentBackground,
        borderRadius: AppRadius.all(AppRadius.r14),
      ),
      child: Row(
        spacing: AppDimensions.g4,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: _Segment(
                label: labels[i],
                on: i == selected,
                onTap: () => onChanged(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.segmentHeight,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? AppColors.surface : null,
          borderRadius: AppRadius.all(AppRadius.r11),
          boxShadow: on ? AppShadows.segmentOn : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.segment.copyWith(
            color: on ? AppColors.text : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
