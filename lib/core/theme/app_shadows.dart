import 'package:flutter/material.dart';

abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0A462E8C), blurRadius: 10, offset: Offset(0, 2)),
  ];
  static const nextCard = [
    BoxShadow(color: Color(0x0F46298C), blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const primaryButton = [
    BoxShadow(color: Color(0x3846298C), blurRadius: 20, offset: Offset(0, 8)),
  ];
  static const heroButton = [
    BoxShadow(color: Color(0x40140832), blurRadius: 24, offset: Offset(0, 10)),
  ];
  static const header = [
    BoxShadow(color: Color(0x473A2077), blurRadius: 34, offset: Offset(0, 14)),
  ];
  static const pointsCard = [
    BoxShadow(color: Color(0x403A2077), blurRadius: 30, offset: Offset(0, 14)),
  ];
  static const headerLogo = [
    BoxShadow(color: Color(0x4D140832), blurRadius: 20, offset: Offset(0, 8)),
  ];
  static const success = [
    BoxShadow(color: Color(0x4746298C), blurRadius: 24, offset: Offset(0, 10)),
  ];
  static const salonLogo = [
    BoxShadow(color: Color(0x1F1D1B26), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const segmentOn = [
    BoxShadow(color: Color(0x1A1D1B26), blurRadius: 3, offset: Offset(0, 1)),
  ];
  static const toggleKnob = [
    BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1)),
  ];
  static const toast = [
    BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const device = [
    BoxShadow(color: Color(0x40281450), blurRadius: 80, offset: Offset(0, 30)),
  ];

  static const focusRing = [
    BoxShadow(color: Color(0xFFEBE5F6), spreadRadius: 3),
  ];

  static const scanLine = [BoxShadow(color: Color(0xFFC9B8F2), blurRadius: 14)];

  static const headerRings = [
    BoxShadow(color: Color(0x09FFFFFF), spreadRadius: 34),
    BoxShadow(color: Color(0x08FFFFFF), spreadRadius: 72),
  ];
}
