import 'package:flutter/material.dart';

class LtrBlockText extends StatelessWidget {
  const LtrBlockText(
    this.text, {
    super.key,
    required this.style,
    this.minWidth,
  });

  final String text;
  final TextStyle style;

  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final child = Text(
      text,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      style: style,
    );
    if (minWidth == null) return SizedBox(width: double.infinity, child: child);
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth!),
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1,
        child: child,
      ),
    );
  }
}
