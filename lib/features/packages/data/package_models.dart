import '../../../core/data/models/salon.dart';
import '../../../core/data/models/subscription.dart';
import '../../../core/network/api_response.dart';

class PackageOfferItemDto {
  const PackageOfferItemDto({
    required this.serviceId,
    required this.name,
    required this.sessions,
  });

  factory PackageOfferItemDto.fromJson(JsonReader json) => PackageOfferItemDto(
    serviceId: json.integer('service_id'),
    name: json.text('name'),
    sessions: json.integer('sessions'),
  );

  final int serviceId;
  final String name;
  final int sessions;
}

class PackageOfferDto {
  const PackageOfferDto({
    required this.id,
    required this.name,
    required this.description,
    required this.kind,
    required this.price,
    required this.originalTotal,
    required this.saving,
    required this.validityDays,
    required this.totalSessions,
    required this.items,
  });

  factory PackageOfferDto.fromJson(JsonReader json) => PackageOfferDto(
    id: json.integer('id'),
    name: json.text('name'),
    description: json.text('description'),
    kind: json.text('kind'),
    price: json.decimal('price'),
    originalTotal: json.decimalOrNull('original_total'),
    saving: json.decimalOrNull('saving'),
    validityDays: json.integer('validity_days'),
    totalSessions: json.integerOrNull('total_sessions'),
    items: json.list('items', PackageOfferItemDto.fromJson),
  );

  final int id;
  final String name;
  final String description;
  final String kind;
  final double price;
  final double? originalTotal;
  final double? saving;
  final int validityDays;
  final int? totalSessions;
  final List<PackageOfferItemDto> items;

  Plan toPlan() => Plan(
    id: id,
    name: name,
    description: description,
    days: validityDays,
    items: [
      for (final item in items)
        PlanItem(
          serviceId: item.serviceId,
          name: item.name,
          count: item.sessions,
        ),
    ],
    price: price,
    originalTotal: originalTotal,
    saving: saving,
  );
}

class OwnedPackageItemDto {
  const OwnedPackageItemDto({
    required this.serviceId,
    required this.name,
    required this.total,
    required this.used,
    required this.remaining,
  });

  factory OwnedPackageItemDto.fromJson(JsonReader json) => OwnedPackageItemDto(
    serviceId: json.integer('service_id'),
    name: json.text('name'),
    total: json.integerOrNull('total'),
    used: json.integerOrNull('used'),
    remaining: json.integerOrNull('remaining'),
  );

  final int serviceId;
  final String name;
  final int? total;
  final int? used;
  final int? remaining;
}

class OwnedPackageDto {
  const OwnedPackageDto({
    required this.id,
    required this.linkId,
    required this.salonName,
    required this.name,
    required this.kind,
    required this.status,
    required this.purchasedAt,
    required this.expiresAt,
    required this.totalSessions,
    required this.remainingSessions,
    required this.items,
    this.requestId,
    this.nextBooking,
    this.price,
  });

  factory OwnedPackageDto.fromJson(JsonReader json) => OwnedPackageDto(
    id: json.string('id'),
    linkId: json.integer('link_id'),
    salonName: json.text('salon_name'),
    name: json.text('name'),
    kind: json.text('kind'),
    status: parseStatus(json.string('status')),
    purchasedAt: json.dateTimeOrNull('purchased_at'),
    expiresAt: json.dateTimeOrNull('expires_at'),
    totalSessions: json.integer('total_sessions'),
    remainingSessions: json.integer('remaining_sessions'),
    items: json.list('items', OwnedPackageItemDto.fromJson),
    requestId: json.integerOrNull('request_id'),
    price: json.decimalOrNull('price'),
    nextBooking: switch (json.objectOrNull('next_booking')) {
      null => null,
      final next => NextPackageBookingDto.fromJson(next),
    },
  );

  static SubscriptionState parseStatus(String value) => switch (value) {
    'active' => SubscriptionState.active,
    'confirmed' => SubscriptionState.confirmed,
    'finished' => SubscriptionState.done,
    'expired' => SubscriptionState.expired,
    'cancelled' => SubscriptionState.cancelled,
    _ => SubscriptionState.unknown,
  };

  final String id;
  final int linkId;
  final String salonName;
  final String name;
  final String kind;
  final SubscriptionState status;
  final DateTime? purchasedAt;
  final DateTime? expiresAt;
  final int totalSessions;
  final int remainingSessions;
  final List<OwnedPackageItemDto> items;
  final int? requestId;
  final NextPackageBookingDto? nextBooking;
  final double? price;

  Subscription toSubscription() => Subscription(
    id: id,
    salonId: linkId,
    name: name,
    items: [
      for (final item in items)
        SubscriptionItem(
          serviceId: item.serviceId,
          name: item.name,
          left:
              item.remaining ?? (items.length == 1 ? remainingSessions : null),
          total: item.total ?? (items.length == 1 ? totalSessions : null),
        ),
    ],
    state: status,
    left: remainingSessions,
    total: totalSessions,
    expiresAt: expiresAt,
    price: price,
    requestId: requestId,
    nextBookingRef: nextBooking?.ref,
    nextBookingAt: nextBooking?.start,
  );
}

class NextPackageBookingDto {
  const NextPackageBookingDto({required this.ref, required this.start});

  factory NextPackageBookingDto.fromJson(JsonReader json) =>
      NextPackageBookingDto(
        ref: json.string('ref'),
        start: parseLocalDateTime(
          '${json.string('date')}T${json.string('start_time')}',
        ),
      );

  final String ref;
  final DateTime start;
}
