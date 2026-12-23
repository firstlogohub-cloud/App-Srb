import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.onChanged,
    this.hint,
    this.keyboardType,
    this.textDirection,
    this.autofillHints,
    this.multiline = false,
    this.maxLength,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;
  final Iterable<String>? autofillHints;
  final bool multiline;
  final int? maxLength;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return Container(
      height: widget.multiline
          ? AppDimensions.textAreaHeight
          : AppDimensions.inputHeight,
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.g14,
        vertical: widget.multiline ? AppDimensions.g12 : 0,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(
          color: focused ? AppColors.accent : AppColors.borderStrong,
          width: 1.5,
        ),
        borderRadius: AppRadius.all(AppRadius.r14),
        boxShadow: focused ? AppShadows.focusRing : null,
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        onChanged: widget.onChanged,
        keyboardType: widget.keyboardType,
        textDirection: widget.textDirection,
        autofillHints: widget.autofillHints,
        maxLines: widget.multiline ? null : 1,
        expands: widget.multiline,
        inputFormatters: [
          if (widget.maxLength case final length?)
            LengthLimitingTextInputFormatter(length),
        ],
        style: AppTextStyles.input,
        cursorColor: AppColors.accent,
        decoration: InputDecoration.collapsed(
          hintText: widget.hint,
          hintStyle: AppTextStyles.input.copyWith(color: AppColors.textMuted),
        ),
      ),
    );
  }
}
