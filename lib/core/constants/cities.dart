import '../data/models/bilingual.dart';

abstract final class Cities {
  static const countryCode = 'sa';
  static const country = Bilingual('السعودية', 'Saudi Arabia');

  static const values = [
    ('riyadh', Bilingual('الرياض', 'Riyadh')),
    ('jeddah', Bilingual('جدة', 'Jeddah')),
    ('makkah', Bilingual('مكة المكرمة', 'Makkah')),
    ('madinah', Bilingual('المدينة المنورة', 'Madinah')),
    ('dammam', Bilingual('الدمام', 'Dammam')),
    ('khobar', Bilingual('الخبر', 'Khobar')),
    ('dhahran', Bilingual('الظهران', 'Dhahran')),
    ('ahsa', Bilingual('الأحساء', 'Al Ahsa')),
    ('qatif', Bilingual('القطيف', 'Qatif')),
    ('jubail', Bilingual('الجبيل', 'Jubail')),
    ('taif', Bilingual('الطائف', 'Taif')),
    ('tabuk', Bilingual('تبوك', 'Tabuk')),
    ('buraydah', Bilingual('بريدة', 'Buraydah')),
    ('unaizah', Bilingual('عنيزة', 'Unaizah')),
    ('hail', Bilingual('حائل', 'Hail')),
    ('abha', Bilingual('أبها', 'Abha')),
    ('khamis_mushait', Bilingual('خميس مشيط', 'Khamis Mushait')),
    ('jazan', Bilingual('جازان', 'Jazan')),
    ('najran', Bilingual('نجران', 'Najran')),
    ('baha', Bilingual('الباحة', 'Al Baha')),
    ('sakaka', Bilingual('سكاكا', 'Sakaka')),
    ('arar', Bilingual('عرعر', 'Arar')),
    ('yanbu', Bilingual('ينبع', 'Yanbu')),
    ('other', Bilingual('أخرى', 'Other')),
  ];

  static Bilingual? nameOf(String id) {
    for (final (key, name) in values) {
      if (key == id) return name;
    }
    return null;
  }
}
