import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_text_styles.dart';

class SalonLogo extends StatelessWidget {
  const SalonLogo(
    this.salonName, {
    super.key,
    this.url = '',
    this.size = AppDimensions.salonLogo,
    this.radius = AppRadius.r14,
  });

  const SalonLogo.large(this.salonName, {super.key, this.url = ''})
    : size = AppDimensions.salonLogoLarge,
      radius = AppRadius.r18;

  final String salonName;
  final String url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: AppRadius.all(radius),
        boxShadow: AppShadows.salonLogo,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.all(radius),
        child: url.isEmpty
            ? _Initial(salonName, size: size)
            : Image.network(
                url,
                fit: BoxFit.cover,
                width: size,
                height: size,
                semanticLabel: salonName,
                errorBuilder: (_, _, _) => _Initial(salonName, size: size),
                loadingBuilder: (_, image, progress) =>
                    progress == null ? image : _Initial(salonName, size: size),
              ),
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial(this.salonName, {required this.size});

  final String salonName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = salonName.trim();
    return ColoredBox(
      color: AppColors.accentSoft,
      child: Center(
        child: Text(
          name.isEmpty ? '' : name.characters.first,
          style: AppTextStyles.h2.copyWith(
            color: AppColors.accent,
            fontSize: size * 0.4,
          ),
        ),
      ),
    );
  }
}
