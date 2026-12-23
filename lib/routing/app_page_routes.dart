import 'package:flutter/material.dart';

class FadePageRoute<T> extends PageRouteBuilder<T> {
  FadePageRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      );
}

class OverlayPageRoute<T> extends PageRouteBuilder<T> {
  OverlayPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (context, animation, _, child) {
          final t = CurvedAnimation(parent: animation, curve: Curves.easeOut);
          return AnimatedBuilder(
            animation: t,
            child: child,
            builder: (context, child) => Opacity(
              opacity: 0.3 + 0.7 * t.value,
              child: Transform.translate(
                offset: Offset(0, 24 * (1 - t.value)),
                child: child,
              ),
            ),
          );
        },
      );
}
