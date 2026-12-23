import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import 'slide_up_in.dart';

class ToastView extends StatelessWidget {
  const ToastView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 20,
      right: 20,
      bottom: 92,
      child: IgnorePointer(
        child: SlideUpIn(
          key: ValueKey(message),
          duration: const Duration(milliseconds: 200),
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.toast,
                borderRadius: AppRadius.all(AppRadius.r14),
                boxShadow: AppShadows.toast,
              ),
              child: Text(message, style: AppTextStyles.toast),
            ),
          ),
        ),
      ),
    );
  }
}
