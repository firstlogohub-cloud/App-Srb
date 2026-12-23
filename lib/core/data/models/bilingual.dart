class Bilingual {
  const Bilingual(this.ar, this.en);

  const Bilingual.same(String value) : ar = value, en = value;

  final String ar;
  final String en;

  String of(bool isArabic) => isArabic ? ar : en;
}
