import 'package:flutter/material.dart';

import '../../core/state/app_scope.dart';
import 'app_chip.dart';

class LanguageChip extends StatelessWidget {
  const LanguageChip({super.key, this.onHero = false});

  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    return AppChip(
      label: settings.isArabic ? 'English' : 'العربية',
      onHero: onHero,
      onTap: settings.toggleLanguage,
    );
  }
}
