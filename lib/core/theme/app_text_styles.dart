import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const String fontFamily = 'Cairo';

  static const base = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.55,
    letterSpacing: 0,
    color: AppColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static final h1 = base.copyWith(
    fontSize: 25,
    fontWeight: FontWeight.w700,
    height: 1.35,
    letterSpacing: -0.2,
  );
  static final h1Hero = h1.copyWith(fontSize: 28, color: Colors.white);
  static final h2 = base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.4,
  );
  static final label = base.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
  );

  static final body = base;
  static final bodySemi = base.copyWith(fontWeight: FontWeight.w600);
  static final bodyBold = base.copyWith(fontWeight: FontWeight.w700);
  static final muted = base.copyWith(color: AppColors.textMuted);
  static final title16 = bodyBold.copyWith(fontSize: 16);
  static final title17 = bodyBold.copyWith(fontSize: 17);

  static final small = base.copyWith(fontSize: 13);
  static final smallMuted = small.copyWith(color: AppColors.textMuted);
  static final smallSemi = small.copyWith(fontWeight: FontWeight.w600);
  static final smallBold = small.copyWith(fontWeight: FontWeight.w700);
  static final xs = base.copyWith(fontSize: 12);
  static final xsMuted = xs.copyWith(color: AppColors.textMuted);
  static final xsAccent = xsSemi.copyWith(color: AppColors.accent);
  static final xsSemi = xs.copyWith(fontWeight: FontWeight.w600);

  static final button = base;

  static final buttonSmall = base.copyWith(fontSize: 14.5);
  static final link = base.copyWith(
    fontWeight: FontWeight.w600,
    color: AppColors.accent,
  );
  static final chip = base;
  static final segment = base.copyWith(
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
  );
  static final badge = base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
  static final navLabel = base;
  static final input = base.copyWith(fontSize: 16);
  static final phoneInput = base.copyWith(fontSize: 18, letterSpacing: 0.5);
  static final countryCode = base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static final otpDigit = base.copyWith(
    fontSize: 26,
    fontWeight: FontWeight.w700,
  );
  static final otpDigitSmall = base.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );
  static final slot = base;

  static final note = base.copyWith(fontSize: 14);
  static final hint = base.copyWith(
    fontSize: 13,
    height: 1.5,
    color: AppColors.textSecondary,
  );
  static final error = base.copyWith(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.5,
    color: AppColors.danger,
  );
  static final toast = base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.white,
  );
  static final offline = base.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.warnText,
  );

  static final keyValue = base.copyWith(fontSize: 14.5);
  static final price = base.copyWith(fontSize: 22, fontWeight: FontWeight.w700);
  static final strike = base.copyWith(
    fontSize: 13,
    color: AppColors.textMuted,
    decoration: TextDecoration.lineThrough,
    decorationColor: AppColors.textMuted,
  );
  static final packageLeft = base.copyWith(
    fontSize: 44,
    fontWeight: FontWeight.w700,
    height: 1,
    color: AppColors.accent,
  );
  static final pointsValue = bodyBold.copyWith(fontSize: 19, height: 1.35);
  static final pointsBalance = base.copyWith(
    fontSize: 46,
    fontWeight: FontWeight.w800,
    height: 1.1,
    color: Colors.white,
  );
  static final nextTime = base.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AppColors.brand,
  );

  static final dateBadgeDay = base.copyWith(
    fontSize: 21,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  static final dateBadgeMonth = base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
  static final nextDateDay = base.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: Colors.white,
  );
  static final nextDateText = base.copyWith(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    height: 1.15,
    color: AppColors.white(0.9),
  );
  static final dayNumber = base.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );
  static final dayText = base.copyWith(
    fontSize: 11.5,
    color: AppColors.textMuted,
  );

  static final headerName = base.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    height: 1.3,
    color: Colors.white,
  );
  static final headerSub = xs.copyWith(color: AppColors.white(0.82));
  static final headerDate = base.copyWith(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: AppColors.white(0.85),
  );
  static final headerGreet = base.copyWith(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.3,
    letterSpacing: -0.2,
    color: Colors.white,
  );
  static final statValue = base.copyWith(
    fontSize: 19,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: Colors.white,
  );
  static final statLabel = base.copyWith(
    fontSize: 11.5,
    height: 1.35,
    color: AppColors.white(0.82),
  );
  static final heroCta = base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.brand,
  );
}
