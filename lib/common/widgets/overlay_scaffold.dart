import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

class OverlayTopBar extends StatelessWidget {
  const OverlayTopBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, top > 10 ? top : 10, 12, 6),
      child: Row(spacing: AppDimensions.g8, children: children),
    );
  }
}

class OverlayFooter extends StatelessWidget {
  const OverlayFooter({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom > 16 ? bottom : 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: Row(spacing: AppDimensions.g12, children: children),
    );
  }
}

class OverlayScaffold extends StatelessWidget {
  const OverlayScaffold({
    super.key,
    required this.topBar,
    required this.body,
    this.belowTopBar,
    this.footer,
    this.bodyKey,
    this.bodyPadding = const EdgeInsets.fromLTRB(20, 8, 20, 28),
  });

  final Widget topBar;
  final Widget? belowTopBar;
  final Widget body;
  final Widget? footer;
  final Key? bodyKey;
  final EdgeInsets bodyPadding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          topBar,
          ?belowTopBar,
          Expanded(
            child: SingleChildScrollView(
              key: bodyKey,
              padding: bodyPadding,
              child: body,
            ),
          ),
          ?footer,
        ],
      ),
    );
  }
}
