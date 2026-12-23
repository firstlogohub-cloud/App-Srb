import 'salon.dart';
import 'subscription.dart';

enum PackageRequestStatus { pending, done, rejected, cancelled, unknown }

class PackageRequest {
  const PackageRequest({
    required this.id,
    required this.salonId,
    required this.packageId,
    required this.name,
    required this.price,
    required this.status,
    required this.createdAt,
    this.decidedAt,
  });

  static const _rejectionShownFor = Duration(days: 30);

  final int id;
  final int salonId;
  final int packageId;
  final String name;
  final double price;
  final PackageRequestStatus status;
  final DateTime createdAt;
  final DateTime? decidedAt;

  bool get isPending => status == PackageRequestStatus.pending;

  String get subscriptionId => 'request-$id';

  bool isSamePackage(PackageRequest other) =>
      salonId == other.salonId && packageId == other.packageId;

  bool isShownAmong(List<PackageRequest> requests) =>
      isPending ||
      status == PackageRequestStatus.rejected &&
          DateTime.now().difference(decidedAt ?? createdAt) <
              _rejectionShownFor &&
          !requests.any((r) => r.id > id && isSamePackage(r));

  Subscription toSubscription(Plan? plan) => Subscription(
    id: subscriptionId,
    salonId: salonId,
    name: name,
    items: [
      for (final item in plan?.items ?? const <PlanItem>[])
        SubscriptionItem(
          serviceId: item.serviceId,
          name: item.name,
          left: null,
          total: item.count,
        ),
    ],
    state: isPending ? SubscriptionState.pending : SubscriptionState.rejected,
    left: 0,
    total: plan?.items.fold<int>(0, (sum, item) => sum + item.count) ?? 0,
    price: price,
    orderRef: '$id',
  );
}
