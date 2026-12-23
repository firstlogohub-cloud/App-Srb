import 'package:dio/dio.dart' show ListFormat, ListParam;

import '../../../core/data/models/booking.dart';
import '../../../core/network/api_response.dart';
import '../../ratings/data/rating_models.dart';
import '../../salons/data/branch_models.dart';

class QuoteDto {
  const QuoteDto({required this.durationMinutes, required this.totalPrice});

  factory QuoteDto.fromJson(JsonReader json) => QuoteDto(
    durationMinutes: json.integer('duration_minutes'),
    totalPrice: json.decimal('total_price'),
  );

  final int durationMinutes;
  final double totalPrice;
}

class SlotDto {
  const SlotDto({required this.time, required this.employeeIds});

  factory SlotDto.fromJson(JsonReader json) => SlotDto(
    time: json.dateTime('time'),
    employeeIds: json.integers('employee_ids'),
  );

  final DateTime time;
  final List<int> employeeIds;
}

class AvailabilityDto {
  const AvailabilityDto({
    required this.durationMinutes,
    required this.totalPrice,
    required this.slots,
  });

  factory AvailabilityDto.fromJson(JsonReader json) => AvailabilityDto(
    durationMinutes: json.integer('duration_minutes'),
    totalPrice: json.decimal('total_price'),
    slots: json.list('slots', SlotDto.fromJson),
  );

  final int durationMinutes;
  final double totalPrice;
  final List<SlotDto> slots;
}

class AvailabilityQuery {
  const AvailabilityQuery({
    required this.date,
    required this.serviceIds,
    this.employeeId,
  });

  static const stepMinutes = 15;

  final DateTime date;
  final List<int> serviceIds;
  final int? employeeId;

  Map<String, dynamic> toQuery() => {
    'date': formatApiDate(date),
    'service_ids': ListParam(serviceIds, ListFormat.csv),
    'employee_id': ?employeeId,
    'step': stepMinutes,
  };
}

class CreateBookingRequest {
  const CreateBookingRequest({
    required this.serviceIds,
    required this.start,
    this.employeeId,
  });

  final List<int> serviceIds;
  final DateTime start;
  final int? employeeId;

  Map<String, dynamic> toJson() => {
    'service_ids': serviceIds,
    'date': formatApiDate(start),
    'start': formatApiTime(start),
    'employee_id': ?employeeId,
  };
}

class RescheduleRequest {
  const RescheduleRequest({required this.start, this.employeeId});

  final DateTime start;
  final int? employeeId;

  Map<String, dynamic> toJson() => {
    'date': formatApiDate(start),
    'start': formatApiTime(start),
    'employee_id': ?employeeId,
  };
}

class BookedServiceDto {
  const BookedServiceDto({
    required this.id,
    required this.name,
    required this.price,
  });

  factory BookedServiceDto.fromJson(JsonReader json) => BookedServiceDto(
    id: json.integer('id'),
    name: json.text('name'),
    price: json.decimal('price'),
  );

  final int id;
  final String name;
  final double price;
}

class BookingDto {
  const BookingDto({
    required this.ref,
    required this.linkId,
    required this.salonName,
    required this.start,
    required this.endTime,
    required this.durationMinutes,
    required this.employee,
    required this.services,
    required this.totalPrice,
    required this.status,
    required this.canCancel,
    required this.canReschedule,
    required this.freeCancelUntil,
    required this.fromApp,
    required this.rescheduleCount,
    required this.lateCancel,
    required this.rating,
    required this.canRate,
    required this.ratingReward,
    required this.package,
  });

  factory BookingDto.fromJson(JsonReader json) => BookingDto(
    ref: json.string('ref'),
    linkId: json.integer('link_id'),
    salonName: json.text('salon_name'),
    start: parseLocalDateTime(
      '${json.string('date')}T${json.string('start_time')}',
    ),
    endTime: json.text('end_time'),
    durationMinutes: json.integerOrNull('duration_minutes'),
    employee: switch (json.objectOrNull('employee')) {
      null => null,
      final employee => EmployeeDto.fromJson(employee),
    },
    services: json.list('services', BookedServiceDto.fromJson),
    totalPrice: json.decimal('total_price'),
    status: parseStatus(json.string('status')),
    canCancel: json.boolean('can_cancel'),
    canReschedule: json.boolean('can_reschedule'),
    freeCancelUntil: json.dateTimeOrNull('free_cancel_until'),
    fromApp: json.booleanOrNull('from_app'),
    rescheduleCount: json.integerOrNull('reschedule_count'),
    lateCancel: json.booleanOrNull('late_cancel') ?? false,
    rating: BookingRatingDto.orNull(json.objectOrNull('rating')),
    canRate: json.booleanOrNull('can_rate') ?? false,
    ratingReward: json.integerOrNull('rating_reward_points') ?? 0,
    package: json.booleanOrNull('from_package') == true
        ? switch (json.objectOrNull('package')) {
            null => null,
            final package => BookingPackage(
              id: package.string('id'),
              name: package.text('name'),
              remainingSessions:
                  package.integerOrNull('remaining_sessions') ?? 0,
            ),
          }
        : null,
  );

  static BookingStatus parseStatus(String value) => switch (value) {
    'pending' => BookingStatus.pending,
    'confirmed' => BookingStatus.confirmed,
    'rejected' => BookingStatus.rejected,
    'cancelled' => BookingStatus.cancelled,
    'completed' => BookingStatus.completed,
    _ => BookingStatus.unknown,
  };

  final String ref;
  final int linkId;
  final String salonName;
  final DateTime start;
  final String endTime;
  final int? durationMinutes;
  final EmployeeDto? employee;
  final List<BookedServiceDto> services;
  final double totalPrice;
  final BookingStatus status;
  final bool canCancel;
  final bool canReschedule;
  final DateTime? freeCancelUntil;
  final bool? fromApp;
  final int? rescheduleCount;
  final bool lateCancel;
  final BookingRatingDto? rating;
  final bool canRate;
  final int ratingReward;
  final BookingPackage? package;

  Booking toBooking() => Booking(
    ref: ref,
    salonId: linkId,
    at: start,
    staffId: employee?.id,
    staffName: employee?.name ?? '',
    items: [
      for (final service in services)
        BookingItem(
          serviceId: service.id,
          name: service.name,
          price: service.price,
        ),
    ],
    totalPrice: totalPrice,
    status: status,
    canCancel: canCancel,
    canReschedule: canReschedule,
    late: lateCancel,
    rating: rating?.toRating(),
    canRate: canRate && rating == null,
    ratingReward: ratingReward,
    package: package,
  );
}

class CancelPreviewDto {
  const CancelPreviewDto({
    required this.ref,
    required this.freeCancel,
    required this.freeCancelUntil,
    required this.cancelFreeHours,
  });

  factory CancelPreviewDto.fromJson(JsonReader json) => CancelPreviewDto(
    ref: json.string('ref'),
    freeCancel: json.boolean('free_cancel'),
    freeCancelUntil: json.dateTimeOrNull('free_cancel_until'),
    cancelFreeHours: json.integer('cancel_free_hours'),
  );

  final String ref;
  final bool freeCancel;
  final DateTime? freeCancelUntil;
  final int cancelFreeHours;
}
