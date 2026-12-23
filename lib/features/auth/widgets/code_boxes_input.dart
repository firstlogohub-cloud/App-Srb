import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';

class CodeBoxesInput extends StatelessWidget {
  const CodeBoxesInput({
    super.key,
    required this.controller,
    required this.length,
    required this.hasError,
    required this.onChanged,
    required this.semanticLabel,
  });

  final TextEditingController controller;
  final int length;
  final bool hasError;
  final ValueChanged<String> onChanged;
  final String semanticLabel;

  bool get _six => length == 6;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: _six ? 8 : 12,
              children: [
                for (var i = 0; i < length; i++)
                  _CodeBox(
                    digit: i < value.text.length ? value.text[i] : '',
                    current: !hasError && i == value.text.length,
                    hasError: hasError,
                    compact: _six,
                  ),
              ],
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [
                  TextInputFormatter.withFunction((_, v) {
                    final digits = AppFormatters.latinDigits(v.text)
                        .replaceAll(RegExp(r'\D'), '');
                    final text = digits.length > length
                        ? digits.substring(0, length)
                        : digits;
                    return TextEditingValue(
                      text: text,
                      selection: TextSelection.collapsed(offset: text.length),
                    );
                  }),
                ],
                onChanged: onChanged,
                decoration: InputDecoration.collapsed(hintText: semanticLabel),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.digit,
    required this.current,
    required this.hasError,
    required this.compact,
  });

  final String digit;
  final bool current;
  final bool hasError;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 46 : 62,
      height: compact ? 58 : 66,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(
          color: hasError
              ? AppColors.danger
              : (current ? AppColors.accent : AppColors.borderStrong),
          width: 1.5,
        ),
        borderRadius: AppRadius.all(compact ? AppRadius.r14 : AppRadius.r16),
        boxShadow: current ? AppShadows.focusRing : null,
      ),
      child: Text(
        digit,
        style: compact ? AppTextStyles.otpDigitSmall : AppTextStyles.otpDigit,
      ),
    );
  }
}
