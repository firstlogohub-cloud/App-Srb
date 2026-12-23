import '../../../core/network/api_response.dart';

class ProfileDto {
  const ProfileDto({
    required this.id,
    required this.phone,
    required this.name,
    required this.language,
    this.email = '',
    this.city = '',
    this.birthDate,
    this.notificationsEnabled = true,
    this.whatsappReminders = true,
  });

  factory ProfileDto.fromJson(JsonReader json) => ProfileDto(
    id: json.integer('id'),
    phone: json.string('phone'),
    name: json.text('name'),
    language: json.text('language'),
    email: json.text('email'),
    city: json.text('city'),
    birthDate: switch (json.stringOrNull('birth_date')) {
      null || '' => null,
      final value => parseLocalDateTime('${value}T00:00'),
    },
    notificationsEnabled: json.booleanOrNull('notifications_enabled') ?? true,
    whatsappReminders: json.booleanOrNull('whatsapp_reminders') ?? true,
  );

  final int id;
  final String phone;
  final String name;
  final String language;
  final String email;
  final String city;
  final DateTime? birthDate;
  final bool notificationsEnabled;
  final bool whatsappReminders;
}

class ProfileUpdate {
  const ProfileUpdate({
    this.name,
    this.language,
    this.email,
    this.city,
    this.birthDate,
    this.notificationsEnabled,
    this.whatsappReminders,
  });

  final String? name;
  final String? language;
  final String? email;
  final String? city;
  final DateTime? birthDate;
  final bool? notificationsEnabled;
  final bool? whatsappReminders;

  bool get isEmpty =>
      name == null &&
      language == null &&
      email == null &&
      city == null &&
      birthDate == null &&
      notificationsEnabled == null &&
      whatsappReminders == null;

  Map<String, dynamic> toJson() => {
    'name': ?name,
    'language': ?language,
    'email': ?email,
    'city': ?city,
    if (birthDate case final date?) 'birth_date': formatApiDate(date),
    'notifications_enabled': ?notificationsEnabled,
    'whatsapp_reminders': ?whatsappReminders,
  };
}

class PhoneChangeRequest {
  const PhoneChangeRequest({
    required this.countryCode,
    required this.phone,
    this.code,
  });

  final String countryCode;
  final String phone;
  final String? code;

  Map<String, dynamic> toJson() => {
    'country_code': countryCode,
    'phone': phone,
    'code': ?code,
  };
}
