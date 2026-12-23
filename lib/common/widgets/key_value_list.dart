import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class KeyValueRow extends StatelessWidget {
  const KeyValueRow({
    super.key,
    required this.label,
    this.value,
    this.valueWidget,
    this.labelColor = AppColors.textMuted,
    this.labelWeight,
    this.bottomPadding = 10,
    this.ltrValue = false,
  });

  final String label;
  final String? value;
  final Widget? valueWidget;
  final Color labelColor;
  final FontWeight? labelWeight;
  final double bottomPadding;

  final bool ltrValue;

  @override
  Widget build(BuildContext context) {
    final v =
        valueWidget ??
        Text(
          value ?? '',
          textAlign: TextAlign.end,
          textDirection: ltrValue ? TextDirection.ltr : null,
          style: AppTextStyles.keyValue.copyWith(fontWeight: FontWeight.w600),
        );
    return Padding(
      padding: EdgeInsets.only(top: 10, bottom: bottomPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimensions.g16,
        children: [
          Text(
            label,
            style: AppTextStyles.keyValue.copyWith(
              color: labelColor,
              fontWeight: labelWeight,
            ),
          ),
          Expanded(
            child: Align(alignment: AlignmentDirectional.centerEnd, child: v),
          ),
        ],
      ),
    );
  }
}

class DividedColumn extends StatelessWidget {
  const DividedColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++)
          i == 0
              ? children[i]
              : DecoratedBox(
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.divider)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: children[i],
                  ),
                ),
      ],
    );
  }
}
