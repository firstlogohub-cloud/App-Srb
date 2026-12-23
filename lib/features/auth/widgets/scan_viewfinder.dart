import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';

class ScanViewfinder extends StatefulWidget {
  const ScanViewfinder({super.key});

  @override
  State<ScanViewfinder> createState() => _ScanViewfinderState();
}

class _ScanViewfinderState extends State<ScanViewfinder>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);
  late final _t = CurvedAnimation(parent: _c, curve: Curves.easeInOut);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 250.0;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            const _Corner(top: true, left: true),
            const _Corner(top: true, left: false),
            const _Corner(top: false, left: true),
            const _Corner(top: false, left: false),
            AnimatedBuilder(
              animation: _t,
              builder: (context, _) => Positioned(
                left: 16,
                right: 16,
                top: size * (0.12 + 0.72 * _t.value),
                child: Container(
                  height: 2,
                  decoration: const BoxDecoration(
                    color: AppColors.scanLine,
                    boxShadow: AppShadows.scanLine,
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

class _Corner extends StatelessWidget {
  const _Corner({required this.top, required this.left});

  final bool top;
  final bool left;

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: Colors.white, width: 4);
    const r = Radius.circular(14);
    return Positioned(
      top: top ? 0 : null,
      bottom: top ? null : 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          border: Border(
            top: top ? side : BorderSide.none,
            bottom: top ? BorderSide.none : side,
            left: left ? side : BorderSide.none,
            right: left ? BorderSide.none : side,
          ),
          borderRadius: BorderRadius.only(
            topLeft: top && left ? r : Radius.zero,
            topRight: top && !left ? r : Radius.zero,
            bottomLeft: !top && left ? r : Radius.zero,
            bottomRight: !top && !left ? r : Radius.zero,
          ),
        ),
      ),
    );
  }
}
