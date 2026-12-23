import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';
import 'tappable.dart';

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.onHero = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = onHero
        ? (AppColors.white(0.14), AppColors.white(0.4), Colors.white)
        : selected
        ? (AppColors.brand, AppColors.brand, Colors.white)
        : (AppColors.surface, AppColors.borderStrong, AppColors.text);
    return Tappable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppDimensions.chipHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.g16),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border, width: 1.5),
          borderRadius: AppRadius.all(AppRadius.r20),
        ),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: AppTextStyles.chip.copyWith(color: fg),
          ),
        ),
      ),
    );
  }
}

class ChipsRow extends StatelessWidget {
  const ChipsRow({
    super.key,
    required this.children,
    this.bottomPadding = AppDimensions.g2,
  });

  final List<Widget> children;

  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth + AppDimensions.pageGutter * 2;
        return OverflowBox(
          fit: OverflowBoxFit.deferToChild,
          minWidth: width,
          maxWidth: width,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(
              AppDimensions.pageGutter,
              AppDimensions.g2,
              AppDimensions.pageGutter,
              bottomPadding,
            ),
            child: Row(spacing: AppDimensions.g8, children: children),
          ),
        );
      },
    );
  }
}
