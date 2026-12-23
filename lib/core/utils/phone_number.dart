import 'formatters.dart';

class PhoneNumber {
  const PhoneNumber(this.countryCode, this.national);

  static const defaultCountryCode = '+966';

  static const _twoDigitCodes = {
    '20',
    '27',
    '30',
    '31',
    '32',
    '33',
    '34',
    '36',
    '39',
    '40',
    '41',
    '43',
    '44',
    '45',
    '46',
    '47',
    '48',
    '49',
    '51',
    '52',
    '53',
    '54',
    '55',
    '56',
    '57',
    '58',
    '60',
    '61',
    '62',
    '63',
    '64',
    '65',
    '66',
    '81',
    '82',
    '84',
    '86',
    '90',
    '91',
    '92',
    '93',
    '94',
    '95',
    '98',
  };

  static PhoneNumber? tryParse(String raw) {
    final text = AppFormatters.latinDigits(raw)
        .replaceAll(RegExp(r'[^\d+]'), '');
    final international = RegExp(r'^(?:\+|00)(\d+)$').firstMatch(text);
    if (international == null) {
      final national = text
          .replaceFirst(RegExp(r'^966'), '')
          .replaceFirst(RegExp('^0'), '');
      return _isSaudiMobile(national)
          ? PhoneNumber(defaultCountryCode, national)
          : null;
    }
    final digits = international.group(1)!;
    if (digits.startsWith('0')) return null;
    final length = digits.startsWith('1') || digits.startsWith('7')
        ? 1
        : digits.length > 1 && _twoDigitCodes.contains(digits.substring(0, 2))
        ? 2
        : 3;
    if (digits.length < length + 4 || digits.length > 15) return null;
    final code = '+${digits.substring(0, length)}';
    final national = digits.substring(length);
    if (code != defaultCountryCode) return PhoneNumber(code, national);
    final local = national.replaceFirst(RegExp('^0'), '');
    return _isSaudiMobile(local) ? PhoneNumber(code, local) : null;
  }

  static bool _isSaudiMobile(String value) =>
      RegExp(r'^5\d{8}$').hasMatch(value);

  final String countryCode;
  final String national;

  bool get isDefaultCountry => countryCode == defaultCountryCode;

  String get requestPhone => isDefaultCountry ? '0$national' : national;

  String get stored => isDefaultCountry ? national : '$countryCode$national';

  String get editable => isDefaultCountry ? '0$national' : stored;
}
