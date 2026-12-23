import 'package:flutter/widgets.dart';

import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class LabeledSection extends StatelessWidget {
  const LabeledSection({
    super.key,
    required this.label,
    required this.children,
    this.gap = AppDimensions.g8,
  });

  final String label;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        Text(label, style: AppTextStyles.label),
        ...children,
      ],
    );
  }
}
