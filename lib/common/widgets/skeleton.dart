import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radius.dart';

class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.height, this.widthFactor = 1});

  final double height;
  final double widthFactor;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widget.widthFactor,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: AppRadius.all(AppRadius.r18),
            gradient: LinearGradient(
              colors: AppGradients.skeleton,
              begin: Alignment(-1 + 4 * _c.value, 0),
              end: Alignment(3 + 4 * _c.value, 0),
              tileMode: TileMode.repeated,
            ),
          ),
        ),
      ),
    );
  }
}
