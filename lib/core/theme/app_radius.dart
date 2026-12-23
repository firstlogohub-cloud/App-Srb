import 'package:flutter/widgets.dart';

abstract final class AppRadius {
  static const double r2 = 2;
  static const double r3 = 3;
  static const double r7 = 7;
  static const double r8 = 8;
  static const double r10 = 10;
  static const double r11 = 11;
  static const double r12 = 12;
  static const double r14 = 14;
  static const double r15 = 15;
  static const double r16 = 16;
  static const double r17 = 17;
  static const double r18 = 18;
  static const double r20 = 20;
  static const double r22 = 22;
  static const double r24 = 24;
  static const double r26 = 26;
  static const double r28 = 28;
  static const double r30 = 30;
  static const double r34 = 34;
  static const double r36 = 36;
  static const double r38 = 38;

  static BorderRadius all(double r) => BorderRadius.all(Radius.circular(r));
  static BorderRadius bottom(double r) => BorderRadius.only(
    bottomLeft: Radius.circular(r),
    bottomRight: Radius.circular(r),
  );
  static BorderRadius top(double r) => BorderRadius.only(
    topLeft: Radius.circular(r),
    topRight: Radius.circular(r),
  );
}
