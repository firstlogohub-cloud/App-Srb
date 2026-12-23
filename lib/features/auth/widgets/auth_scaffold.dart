import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.children,
    this.bottom,
    this.centered = false,
    this.padded = true,
    this.background = AppColors.background,
  });

  final List<Widget> children;
  final Widget? bottom;

  final bool centered;

  final bool padded;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final padding = padded
        ? EdgeInsets.fromLTRB(
            24,
            safe.top > 16 ? safe.top : 16,
            24,
            safe.bottom > 24 ? safe.bottom : 24,
          )
        : EdgeInsets.only(bottom: safe.bottom);
    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: centered
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  ...children,
                  if (bottom != null) ...[const Spacer(), bottom!],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
