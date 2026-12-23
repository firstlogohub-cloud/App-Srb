import 'package:intl/intl.dart';

class AppFormatters {
  const AppFormatters(this.isArabic);

  final bool isArabic;

  String get _locale => isArabic ? 'ar' : 'en_GB';

  String _fmt(String pattern, DateTime d) =>
      latinDigits(DateFormat(pattern, _locale).format(d));

  String longDate(DateTime d) =>
      _fmt(isArabic ? 'EEEE، d MMMM' : 'EEEE d MMMM', d);

  String shortDate(DateTime d) => _fmt('d MMMM y', d);

  String dayMonth(DateTime d) => _fmt(isArabic ? 'd MMMM' : 'd MMM', d);

  String weekdayShort(DateTime d) => _fmt(isArabic ? 'EEEE' : 'EEE', d);

  String weekdayName(int weekday) => weekdayShort(DateTime(2024, 1, weekday));

  String monthShort(DateTime d) => _fmt(isArabic ? 'MMMM' : 'MMM', d);

  String weekdayDayMonth(DateTime d) =>
      _fmt(isArabic ? 'EEEE، d MMMM' : 'EEE d MMM', d);

  String time(DateTime d) =>
      '${timeOnly(d)} ${d.hour < 12 ? (isArabic ? 'ص' : 'AM') : (isArabic ? 'م' : 'PM')}';

  String timeOnly(DateTime d) => '${(d.hour + 11) % 12 + 1}:${_pad(d.minute)}';

  String fullWhen(DateTime d) => '${longDate(d)} · ${time(d)}';

  String money(num n) {
    final text = n == n.roundToDouble()
        ? n.toStringAsFixed(0)
        : n.toStringAsFixed(2);
    return isArabic ? '$text ر.س' : 'SAR $text';
  }

  String points(int? n) =>
      n == null ? '—' : NumberFormat('#,##0', 'en').format(n);

  String visits(int n) {
    if (!isArabic) return '$n ${n == 1 ? 'visit' : 'visits'}';
    if (n == 1) return 'زيارة واحدة';
    if (n == 2) return 'زيارتان';
    return n <= 10 ? '$n زيارات' : '$n زيارة';
  }

  String days(int n) {
    if (!isArabic) return '$n ${n == 1 ? 'day' : 'days'}';
    if (n == 1) return 'يوم واحد';
    if (n == 2) return 'يومين';
    return n <= 10 ? '$n أيام' : '$n يومًا';
  }

  String hours(int n) {
    if (!isArabic) return '$n ${n == 1 ? 'hour' : 'hours'}';
    if (n == 1) return 'ساعة';
    if (n == 2) return 'ساعتين';
    return n >= 3 && n <= 10 ? '$n ساعات' : '$n ساعة';
  }

  String get listSeparator => isArabic ? '، ' : ', ';

  static String _localPhone(String p) =>
      RegExp(r'^966\d{9}$').hasMatch(p) ? p.substring(3) : p;

  static String phone(String raw) {
    final p = _localPhone(raw);
    if (p.length != 9 || p.startsWith('+')) {
      return p.isEmpty || p.startsWith('+') ? p : '+$p';
    }
    return '+966 ${p.substring(0, 2)} ${p.substring(2, 5)} ${p.substring(5)}';
  }

  static String maskedPhone(String raw) {
    final p = _localPhone(raw);
    if (p.length != 9 || p.startsWith('+')) return phone(p);
    return '+966 ${p.substring(0, 2)} ••• ••${p.substring(p.length - 2)}';
  }

  static String ltr(String s) => '\u2066$s\u2069';

  static String countdown(int seconds) =>
      '${seconds ~/ 60}:${pad2(seconds % 60)}';

  static String pad2(int n) => _pad(n);

  static String _pad(int n) => n.toString().padLeft(2, '0');

  static String latinDigits(String s) {
    final b = StringBuffer();
    for (final r in s.runes) {
      if (r >= 0x0660 && r <= 0x0669) {
        b.writeCharCode(0x30 + r - 0x0660);
      } else if (r >= 0x06F0 && r <= 0x06F9) {
        b.writeCharCode(0x30 + r - 0x06F0);
      } else {
        b.writeCharCode(r);
      }
    }
    return b.toString();
  }
}
