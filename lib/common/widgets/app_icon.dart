import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_dimensions.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.asset, {
    super.key,
    this.size = AppDimensions.icon,
    this.color,
    this.flipInRtl = false,
  });

  const AppIcon.small(
    this.asset, {
    super.key,
    this.color,
    this.flipInRtl = false,
  }) : size = AppDimensions.iconSmall;

  const AppIcon.large(
    this.asset, {
    super.key,
    this.color,
    this.flipInRtl = false,
  }) : size = AppDimensions.iconLarge;

  final String asset;
  final double size;
  final Color? color;

  final bool flipInRtl;

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? Colors.black;
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      matchTextDirection: flipInRtl,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}
