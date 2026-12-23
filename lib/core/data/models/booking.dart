import 'booking_rating.dart';

enum BookingStatus {
  pending,
  confirmed,
  rejected,
  cancelled,
  completed,
  unknown,
}

class BookingItem {
  const BookingItem({
    required this.serviceId,
    required this.name,
    required this.price,
    this.subscriptionId,
  });

  final int serviceId;
  final String name;
  final double price;
  final String? subscriptionId;

  bool get fromPackage => subscriptionId != null;

  BookingItem fromSubscription(String id) => BookingItem(
    serviceId: serviceId,
    name: name,
    price: price,
    subscriptionId: id,
  );
}

class BookingPackage {
  const BookingPackage({
    required this.id,
    required this.name,
    required this.remainingSessions,
  });

  final String id;
  final String name;
  final int remainingSessions;
}

class Booking {
  const Booking({
    required this.ref,
    required this.salonId,
    required this.at,
    required this.staffId,
    required this.staffName,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.canCancel,
    required this.canReschedule,
    this.late = false,
    this.rating,
    this.canRate = false,
    this.ratingReward = 0,
    this.package,
  });

  final String ref;
  final int salonId;
  final DateTime at;
  final int? staffId;
  final String staffName;
  final List<BookingItem> items;
  final double totalPrice;
  final BookingStatus status;
  final bool canCancel;
  final bool canReschedule;
  final bool late;
  final BookingRating? rating;
  final bool canRate;
  final int ratingReward;
  final BookingPackage? package;

  Booking withItems(List<BookingItem> value) => Booking(
    ref: ref,
    salonId: salonId,
    at: at,
    staffId: staffId,
    staffName: staffName,
    items: value,
    totalPrice: totalPrice,
    status: status,
    canCancel: canCancel,
    canReschedule: canReschedule,
    late: late,
    rating: rating,
    canRate: canRate,
    ratingReward: ratingReward,
    package: package,
  );

  Booking rated(BookingRating rating) => Booking(
    ref: ref,
    salonId: salonId,
    at: at,
    staffId: staffId,
    staffName: staffName,
    items: items,
    totalPrice: totalPrice,
    status: status,
    canCancel: canCancel,
    canReschedule: canReschedule,
    late: late,
    rating: rating,
    ratingReward: ratingReward,
    package: package,
  );

  bool get isUpcoming =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  bool get isOver =>
      status == BookingStatus.rejected ||
      status == BookingStatus.cancelled ||
      status == BookingStatus.completed;

  bool get forfeited => late && items.any((i) => i.fromPackage);

  bool get isPending => status == BookingStatus.pending;
}
