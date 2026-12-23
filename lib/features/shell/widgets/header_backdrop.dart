import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_shadows.dart';

class HeaderBackdrop extends StatelessWidget {
  const HeaderBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(gradient: AppGradients.header)),
        DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.headerGlow),
        ),
        DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.headerShine),
        ),
        PositionedDirectional(
          start: -120,
          top: -170,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white(0.16)),
              boxShadow: AppShadows.headerRings,
            ),
          ),
        ),
        PositionedDirectional(
          end: -70,
          bottom: -90,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.headerOrb,
            ),
          ),
        ),
      ],
    );
  }
}
