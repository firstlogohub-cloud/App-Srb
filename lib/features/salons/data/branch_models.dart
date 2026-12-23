import '../../../core/data/models/day_hours.dart';
import '../../../core/data/models/salon.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_response.dart';

class BranchDto {
  const BranchDto({
    required this.linkId,
    required this.salonName,
    required this.branchName,
    required this.area,
    this.logoUrl = '',
  });

  factory BranchDto.fromJson(JsonReader json) => BranchDto(
    linkId: json.integer('link_id'),
    salonName: json.text('salon_name'),
    branchName: json.text('branch_name'),
    area: json.text('area'),
    logoUrl: json.text('logo_url'),
  );

  final int linkId;
  final String salonName;
  final String branchName;
  final String area;
  final String logoUrl;

  Salon toSalon() => Salon(
    id: linkId,
    name: salonName,
    area: {branchName, area}.where((part) => part.isNotEmpty).join(' · '),
    logoUrl: logoUrl,
  );
}

class BranchDetailsDto {
  const BranchDetailsDto({
    required this.branch,
    required this.city,
    required this.street,
    required this.address,
    required this.description,
    required this.whatsapp,
    required this.whatsappUrl,
    required this.phone,
    required this.phoneUrl,
    required this.mapUrl,
    required this.cancelFreeHours,
    this.workingHours = const [],
  });

  factory BranchDetailsDto.fromJson(JsonReader json) => BranchDetailsDto(
    branch: BranchDto.fromJson(json),
    city: json.text('city'),
    street: json.text('street'),
    address: json.text('address'),
    description: json.text('description'),
    whatsapp: json.text('whatsapp'),
    whatsappUrl: json.text('whatsapp_url'),
    phone: json.text('phone'),
    phoneUrl: json.text('phone_url'),
    mapUrl: json.text('map_url'),
    cancelFreeHours: json.integer('cancel_free_hours'),
    workingHours: json.has('working_hours')
        ? json.readableList('working_hours', _dayHours).$1
        : const [],
  );

  final BranchDto branch;
  final String city;
  final String street;
  final String address;
  final String description;
  final String whatsapp;
  final String whatsappUrl;
  final String phone;
  final String phoneUrl;
  final String mapUrl;
  final int cancelFreeHours;
  final List<DayHours> workingHours;

  static const _weekdays = {
    'monday': DateTime.monday,
    'tuesday': DateTime.tuesday,
    'wednesday': DateTime.wednesday,
    'thursday': DateTime.thursday,
    'friday': DateTime.friday,
    'saturday': DateTime.saturday,
    'sunday': DateTime.sunday,
  };

  static DayHours _dayHours(JsonReader json) {
    final weekday = _weekdays[json.string('day').toLowerCase()];
    if (weekday == null) throw const ApiException.unexpectedFormat();
    if (!json.boolean('open')) return DayHours.closed(weekday);
    DateTime time(String key) =>
        parseLocalDateTime('2000-01-01T${json.string(key)}');
    return DayHours.open(weekday, time('start'), time('end'));
  }

  SalonContact toContact() => SalonContact(
    whatsapp: whatsapp,
    whatsappUrl: whatsappUrl,
    phone: phone,
    phoneUrl: phoneUrl,
    address: address.isNotEmpty
        ? address
        : {
            street,
            branch.area,
            city,
          }.where((part) => part.isNotEmpty).join(' · '),
    mapUrl: mapUrl,
  );
}

class ServiceDto {
  const ServiceDto({
    required this.id,
    required this.name,
    required this.price,
    required this.durationMinutes,
  });

  factory ServiceDto.fromJson(JsonReader json) => ServiceDto(
    id: json.integer('id'),
    name: json.text('name'),
    price: json.decimal('price'),
    durationMinutes: json.integer('duration_minutes'),
  );

  final int id;
  final String name;
  final double price;
  final int durationMinutes;

  SalonService toSalonService() =>
      SalonService(id: id, name: name, minutes: durationMinutes, price: price);
}

class EmployeeDto {
  const EmployeeDto({required this.id, required this.name});

  factory EmployeeDto.fromJson(JsonReader json) =>
      EmployeeDto(id: json.integer('id'), name: json.text('name'));

  final int id;
  final String name;

  StaffMember toStaffMember() => StaffMember(id: id, name: name);
}
