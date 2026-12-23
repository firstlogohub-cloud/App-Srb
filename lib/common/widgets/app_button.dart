import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_icon.dart';
import 'app_spinner.dart';
import 'press_scale.dart';

enum AppButtonVariant { primary, secondary, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.small = false,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.minWidth,
    this.minHeight,
    this.background,
    this.foreground,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.small = false,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.minWidth,
    this.minHeight,
  }) : variant = AppButtonVariant.secondary,
       background = null,
       foreground = null;

  const AppButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.foreground,
  }) : variant = AppButtonVariant.ghost,
       small = false,
       loading = false,
       expand = true,
       minWidth = null,
       minHeight = null,
       background = null;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  }) : variant = AppButtonVariant.danger,
       small = false,
       icon = null,
       expand = true,
       minWidth = null,
       minHeight = null,
       background = null,
       foreground = null;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool small;
  final String? icon;

  final bool loading;

  final bool expand;
  final double? minWidth;
  final double? minHeight;

  final Color? background;
  final Color? foreground;

  bool get _enabled => onPressed != null && !loading;

  @override
  Widget build(BuildContext context) {
    final fg =
        foreground ??
        switch (variant) {
          AppButtonVariant.primary || AppButtonVariant.danger => Colors.white,
          AppButtonVariant.secondary => AppColors.text,
          AppButtonVariant.ghost => AppColors.accent,
        };
    final radius = small ? AppRadius.r14 : AppRadius.r16;
    final height =
        minHeight ??
        (small || variant == AppButtonVariant.ghost
            ? AppDimensions.buttonHeightSmall
            : AppDimensions.buttonHeight);
    final isPrimary = variant == AppButtonVariant.primary && background == null;

    final decoration = BoxDecoration(
      color:
          background ??
          switch (variant) {
            AppButtonVariant.primary => null,
            AppButtonVariant.secondary => AppColors.surface,
            AppButtonVariant.ghost => Colors.transparent,
            AppButtonVariant.danger => AppColors.danger,
          },
      gradient: isPrimary ? AppGradients.primary : null,
      boxShadow: isPrimary ? AppShadows.primaryButton : null,
      borderRadius: AppRadius.all(radius),
      border: variant == AppButtonVariant.secondary
          ? Border.all(color: AppColors.borderStrong, width: 1.5)
          : null,
    );

    final text = (small ? AppTextStyles.buttonSmall : AppTextStyles.button)
        .copyWith(color: fg);
    final content = loading
        ? AppSpinner(dark: fg != Colors.white)
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppDimensions.g8,
            children: [
              if (icon != null) AppIcon(icon!, color: fg),
              Flexible(
                child: Text(label, style: text, textAlign: TextAlign.center),
              ),
            ],
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      child: Opacity(
        opacity: _enabled || loading ? 1 : 0.42,
        child: PressScale(
          onTap: _enabled ? onPressed : null,
          child: Container(
            width: expand ? double.infinity : null,
            constraints: BoxConstraints(
              minHeight: height,
              minWidth: minWidth ?? 0,
            ),
            padding: EdgeInsets.symmetric(horizontal: small ? 16 : 20),
            decoration: decoration,
            alignment: expand ? Alignment.center : null,
            child: expand ? content : Center(widthFactor: 1, child: content),
          ),
        ),
      ),
    );
  }
}
