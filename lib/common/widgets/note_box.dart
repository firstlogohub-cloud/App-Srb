import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_icon.dart';
import 'tappable.dart';

enum NoteTone { warn, ok, info }

class NoteBox extends StatelessWidget {
  const NoteBox({
    super.key,
    required this.child,
    this.tone = NoteTone.warn,
    this.icon,
    this.onTap,
  });

  NoteBox.text(
    String text, {
    super.key,
    this.tone = NoteTone.warn,
    this.icon,
    this.onTap,
  }) : child = Text(text);

  final Widget child;
  final NoteTone tone;
  final String? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      NoteTone.warn => (AppColors.warnBackground, AppColors.warnText),
      NoteTone.ok => (AppColors.okBackground, AppColors.okText),
      NoteTone.info => (AppColors.accentSoft, AppColors.text),
    };
    final box = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.g12,
        horizontal: AppDimensions.g14,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.all(AppRadius.r16),
      ),
      child: DefaultTextStyle(
        style: AppTextStyles.note.copyWith(color: fg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimensions.g10,
          children: [
            if (icon != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AppIcon.small(icon!, color: fg),
              ),
            Expanded(child: child),
          ],
        ),
      ),
    );
    return onTap == null ? box : Tappable(onTap: onTap, child: box);
  }
}
