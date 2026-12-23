import 'package:flutter_bloc/flutter_bloc.dart';

class AppSettings extends Cubit<bool> {
  AppSettings({bool isArabic = true}) : super(isArabic);

  bool get isArabic => state;

  String get languageCode => isArabic ? 'ar' : 'en';

  void setArabic(bool value) => emit(value);

  void toggleLanguage() => setArabic(!isArabic);
}
