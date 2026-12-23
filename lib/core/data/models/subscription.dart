enum PaymentMethod { salon, online }

enum SubscriptionState {
  active,
  confirmed,
  pending,
  rejected,
  done,
  expired,
  cancelled,
  unknown,
}

class SubscriptionItem {
  const SubscriptionItem({
    required this.serviceId,
    required this.name,
    required this.left,
    required this.total,
  });

  final int serviceId;
  final String name;
  final int? left;
  final int? total;
}

class Subscription {
  const Subscription({
    required this.id,
    required this.salonId,
    required this.name,
    required this.items,
    required this.state,
    required this.left,
    required this.total,
    this.expiresAt,
    this.price,
    this.orderRef,
    this.requestId,
    this.nextBookingRef,
    this.nextBookingAt,
  });

  final String id;
  final int salonId;
  final String name;
  final List<SubscriptionItem> items;
  final SubscriptionState state;
  final int left;
  final int total;
  final DateTime? expiresAt;
  final double? price;
  final String? orderRef;
  final int? requestId;
  final String? nextBookingRef;
  final DateTime? nextBookingAt;

  Subscription withPrice(double? value) => value == null || price != null
      ? this
      : Subscription(
          id: id,
          salonId: salonId,
          name: name,
          items: items,
          state: state,
          left: left,
          total: total,
          expiresAt: expiresAt,
          price: value,
          orderRef: orderRef,
          requestId: requestId,
          nextBookingRef: nextBookingRef,
          nextBookingAt: nextBookingAt,
        );

  int? get daysLeft {
    final end = expiresAt;
    if (end == null) return null;
    final now = DateTime.now();
    final days = DateTime.utc(
      end.year,
      end.month,
      end.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    return days < 0 ? 0 : days;
  }
}
