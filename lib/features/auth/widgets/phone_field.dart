import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';

class PhoneField extends StatefulWidget {
  const PhoneField({
    super.key,
    required this.controller,
    required this.hasError,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool hasError;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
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
    final border = widget.hasError
        ? AppColors.danger
        : (focused ? AppColors.accent : AppColors.borderStrong);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        height: AppDimensions.fieldHeight,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: border, width: 1.5),
          borderRadius: AppRadius.all(AppRadius.r16),
          boxShadow: focused ? AppShadows.focusRing : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.g14,
              ),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: AppColors.border)),
              ),
              child: Text('+966', style: AppTextStyles.countryCode),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.g14,
                ),
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.send,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  inputFormatters: [
                    TextInputFormatter.withFunction(
                      (_, v) =>
                          v.copyWith(text: AppFormatters.latinDigits(v.text)),
                    ),
                    TextInputFormatter.withFunction(
                      (old, v) =>
                          v.text.length > 24 ||
                              RegExp(r'\d').allMatches(v.text).length > 17
                          ? old
                          : v,
                    ),
                  ],
                  onChanged: widget.onChanged,
                  onSubmitted: (_) => widget.onSubmitted(),
                  style: AppTextStyles.phoneInput,
                  cursorColor: AppColors.accent,
                  decoration: InputDecoration.collapsed(
                    hintText: '05X XXX XXXX',
                    hintStyle: AppTextStyles.phoneInput.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
