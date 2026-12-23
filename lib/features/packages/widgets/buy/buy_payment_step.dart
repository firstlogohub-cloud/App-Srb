import 'package:flutter/material.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../common/widgets/key_value_list.dart';
import '../../../../common/widgets/note_box.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';

class BuyPaymentStep extends StatelessWidget {
  const BuyPaymentStep({super.key, required this.title, required this.price});

  final String title;
  final String price;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        Text(t.payT, style: AppTextStyles.h2),
        NoteBox.text(t.paySim, icon: AppIcons.info),
        AppCard(
          child: KeyValueRow(label: title, value: price),
        ),
      ],
    );
  }
}
