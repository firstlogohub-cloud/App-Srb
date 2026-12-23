import 'package:flutter/material.dart';

import '../../../../common/widgets/tappable.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';

class TimeSlot {
  const TimeSlot({
    required this.label,
    required this.semanticLabel,
    required this.available,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool available;
  final bool selected;
  final VoidCallback onTap;
}

class SlotGrid extends StatelessWidget {
  const SlotGrid({super.key, required this.slots});

  final List<TimeSlot> slots;

  static const _columns = 4;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimensions.g8,
      children: [
        for (var r = 0; r < slots.length; r += _columns)
          Row(
            spacing: AppDimensions.g8,
            children: [
              for (var c = r; c < r + _columns; c++)
                Expanded(
                  child: c < slots.length
                      ? _SlotButton(slot: slots[c])
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}

class _SlotButton extends StatelessWidget {
  const _SlotButton({required this.slot});

  final TimeSlot slot;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = !slot.available
        ? (AppColors.neutralFill, Colors.transparent, AppColors.textDisabled)
        : slot.selected
        ? (AppColors.accent, AppColors.accent, Colors.white)
        : (AppColors.surface, AppColors.borderSoft, AppColors.text);
    return Semantics(
      label: slot.semanticLabel,
      selected: slot.selected,
      enabled: slot.available,
      excludeSemantics: true,
      child: Tappable(
        onTap: slot.available ? slot.onTap : null,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.slotHeight,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: 1.5),
            borderRadius: AppRadius.all(AppRadius.r14),
          ),
          child: Text(
            slot.label,
            textDirection: TextDirection.ltr,
            style: AppTextStyles.slot.copyWith(
              color: fg,
              decoration: slot.available ? null : TextDecoration.lineThrough,
              decorationColor: fg,
            ),
          ),
        ),
      ),
    );
  }
}
