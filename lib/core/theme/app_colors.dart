import 'package:flutter/material.dart';

abstract final class AppColors {
  static const brand = Color(0xFF46298C);
  static const accent = Color(0xFF6242AB);
  static const accentSoft = Color(0xFFEBE5F6);
  static const gradientStart = Color(0xFF7856C4);
  static const gradientEnd = Color(0xFF46298C);
  static const headerMid = Color(0xFF5A36A8);
  static const headerEnd = Color(0xFF3A2077);
  static const headerGlow = Color(0x8C9B76EC);

  static const background = Color(0xFFF5F2FB);
  static const surface = Color(0xFFFFFFFF);
  static const desktopBackdrop = Color(0xFFE4DEEF);
  static const deviceRing = Color(0xFF1D1B26);
  static const scanBackground = Color(0xFF141210);
  static const scanLine = Color(0xFFC9B8F2);

  static const text = Color(0xFF1D1B26);
  static const textMuted = Color(0xFF6B6880);
  static const textSecondary = Color(0xFF5C5872);
  static const textDisabled = Color(0xFF9A96AC);

  static const border = Color(0xFFE9E5F1);
  static const borderStrong = Color(0xFFD9D3E6);
  static const borderSoft = Color(0xFFE6E3EE);
  static const divider = Color(0xFFEFECF5);
  static const checkBorder = Color(0xFFC6BFD8);
  static const dashed = Color(0xFFD2CCE0);
  static const starOff = Color(0xFFC9C1DC);
  static const stepOff = Color(0xFFE1DCEC);

  static const segmentBackground = Color(0xFFECE8F4);
  static const skeletonHighlight = Color(0xFFF7F5FB);
  static const neutralFill = Color(0xFFEFECF5);

  static const danger = Color(0xFFA8222A);
  static const warnBackground = Color(0xFFFFF0D4);
  static const warnText = Color(0xFF5C3A00);
  static const okBackground = Color(0xFFE2F1E7);
  static const okText = Color(0xFF185A39);
  static const waitBackground = Color(0xFFFFEFCF);
  static const waitText = Color(0xFF6A4300);
  static const redBackground = Color(0xFFFBE3E3);
  static const redText = Color(0xFF8E1C22);
  static const offlineBackground = Color(0xFFFFE7B8);
  static const pendingAmber = Color(0xFFB7791F);

  static const scrim = Color(0x75140E24);
  static const toast = Color(0xFF1D1B26);

  static Color white(double opacity) => Colors.white.withValues(alpha: opacity);
}
