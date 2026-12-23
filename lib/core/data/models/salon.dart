import 'day_hours.dart';

class SalonService {
  const SalonService({
    required this.id,
    required this.name,
    required this.minutes,
    required this.price,
  });

  final int id;
  final String name;
  final int minutes;
  final double price;
}

class StaffMember {
  const StaffMember({required this.id, required this.name, this.role = ''});

  final int id;
  final String name;
  final String role;
}

enum PlanKind { monthly, quarterly, yearly }

enum PlanTag { popular, bestValue }

class PlanItem {
  const PlanItem({
    required this.serviceId,
    required this.name,
    required this.count,
  });

  final int serviceId;
  final String name;
  final int count;
}

class Plan {
  const Plan({
    required this.id,
    required this.name,
    required this.description,
    required this.days,
    required this.items,
    required this.price,
    this.originalTotal,
    this.saving,
    this.tag,
  });

  final int id;
  final String name;
  final String description;
  final int days;
  final List<PlanItem> items;
  final double price;
  final double? originalTotal;
  final double? saving;
  final PlanTag? tag;

  bool get neverExpires => days == 0;

  PlanKind? get kind => switch (days) {
    >= 28 && <= 31 => PlanKind.monthly,
    >= 84 && <= 93 => PlanKind.quarterly,
    >= 360 && <= 366 => PlanKind.yearly,
    _ => null,
  };

  int? get savingPercent {
    final base = originalTotal;
    final saved = saving;
    if (base == null || saved == null || base <= 0 || saved <= 0) return null;
    return (saved / base * 100).round();
  }
}

class SalonContact {
  const SalonContact({
    required this.whatsapp,
    required this.whatsappUrl,
    required this.phone,
    required this.phoneUrl,
    required this.address,
    required this.mapUrl,
  });

  final String whatsapp;
  final String whatsappUrl;
  final String phone;
  final String phoneUrl;
  final String address;
  final String mapUrl;
}

class Salon {
  const Salon({
    required this.id,
    required this.name,
    required this.area,
    this.logoUrl = '',
  });

  final int id;
  final String name;
  final String area;
  final String logoUrl;

  Salon withLogo(String logoUrl) =>
      Salon(id: id, name: name, area: area, logoUrl: logoUrl);
}

class SalonCatalog {
  const SalonCatalog({
    this.policyHours,
    this.contact,
    this.workingHours = const [],
    this._staff,
    this._services,
    this._plans,
  });

  final int? policyHours;
  final SalonContact? contact;
  final List<DayHours> workingHours;
  final List<StaffMember>? _staff;
  final List<SalonService>? _services;
  final List<Plan>? _plans;

  bool get hasStaff => _staff != null;
  bool get hasServices => _services != null;
  bool get hasPlans => _plans != null;

  List<StaffMember> get staff => _staff ?? const [];
  List<SalonService> get services => _services ?? const [];
  List<Plan> get plans => _plans ?? const [];

  SalonCatalog copyWith({
    int? policyHours,
    SalonContact? contact,
    List<DayHours>? workingHours,
    List<StaffMember>? staff,
    List<SalonService>? services,
    List<Plan>? plans,
  }) => SalonCatalog(
    policyHours: policyHours ?? this.policyHours,
    contact: contact ?? this.contact,
    workingHours: workingHours ?? this.workingHours,
    staff: staff ?? _staff,
    services: services ?? _services,
    plans: plans ?? _plans,
  );

  SalonService? service(int id) =>
      services.where((s) => s.id == id).firstOrNull;

  StaffMember? staffMember(int? id) =>
      staff.where((s) => s.id == id).firstOrNull;

  Plan? plan(int id) => plans.where((p) => p.id == id).firstOrNull;
}
