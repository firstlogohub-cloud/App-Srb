import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

class AppSpinner extends StatefulWidget {
  const AppSpinner({super.key, this.dark = false});

  final bool dark;

  @override
  State<AppSpinner> createState() => _AppSpinnerState();
}

class _AppSpinnerState extends State<AppSpinner>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final track = widget.dark
        ? AppColors.text.withValues(alpha: 0.15)
        : AppColors.white(0.35);
    final head = widget.dark ? AppColors.text : Colors.white;
    return RotationTransition(
      turns: _c,
      child: CustomPaint(
        size: const Size.square(AppDimensions.spinner),
        painter: _RingPainter(track, head),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.track, this.head);

  final Color track;
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    const w = 2.5;
    final rect = (Offset.zero & size).deflate(w / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    canvas.drawOval(rect, p..color = track);
    canvas.drawArc(rect, -3 * math.pi / 4, math.pi / 2, false, p..color = head);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.track != track || old.head != head;
}
