import '../../../features/loyalty/data/loyalty_models.dart';
import '../models/booking.dart';
import '../models/package_request.dart';
import '../models/salon.dart';
import '../models/subscription.dart';
import 'store_core.dart';
import 'store_types.dart';

mixin AccountQueries on StoreCore {
  LoyaltyAccount? get salonLoyalty =>
      state.loyalty?.where((account) => account.linkId == salonId).firstOrNull;

  bool get showsLoyalty => state.loyalty == null || salonLoyalty != null;

  List<Subscription> subscriptions([int? salon]) =>
      _allSubscriptions.where((x) => x.salonId == (salon ?? salonId)).toList();

  List<PackageRequest> get packageRequests => state.packageRequests ?? const [];

  Iterable<Subscription> get _allSubscriptions => [
    for (final package in state.packages ?? const <Subscription>[])
      package.withPrice(_requestPrice(package.requestId)),
    for (final request in packageRequests)
      if (request.isShownAmong(packageRequests))
        request.toSubscription(
          request.salonId == salonId ? catalog?.plan(request.packageId) : null,
        ),
  ];

  double? _requestPrice(int? requestId) => requestId == null
      ? null
      : packageRequests.where((r) => r.id == requestId).firstOrNull?.price;

  List<Subscription> activeSubscriptions([int? salon]) =>
      subscriptions(salon)
          .where((x) => x.state == SubscriptionState.active)
          .toList()
        ..sort((a, b) {
          if (a.expiresAt == null) return b.expiresAt == null ? 0 : 1;
          if (b.expiresAt == null) return -1;
          return a.expiresAt!.compareTo(b.expiresAt!);
        });

  Subscription? subscription(String id) =>
      _allSubscriptions.where((s) => s.id == id).firstOrNull;

  List<Subscription> pendingSubscriptions([int? salon]) =>
      subscriptions(salon)
          .where((x) => x.state == SubscriptionState.pending)
          .toList();

  ServiceBalance balance(int serviceId) {
    var left = 0;
    var total = 0;
    var endless = false;
    DateTime? maxExpiry;
    for (final x in activeSubscriptions()) {
      for (final i in x.items) {
        final itemLeft = i.left ?? 0;
        if (i.serviceId != serviceId || itemLeft <= 0) continue;
        left += itemLeft;
        total += i.total ?? itemLeft;
        final end = x.expiresAt;
        if (end == null) {
          endless = true;
        } else if (maxExpiry == null || end.isAfter(maxExpiry)) {
          maxExpiry = end;
        }
      }
    }
    return ServiceBalance(left, total, endless ? null : maxExpiry);
  }

  List<int> packageServiceIds() => [
    for (final s in catalog?.services ?? const <SalonService>[])
      if (balance(s.id).left > 0) s.id,
  ];

  List<Booking> upcomingBookings([int? salon]) => [
    for (final b in state.upcoming ?? const <Booking>[])
      if (b.salonId == (salon ?? salonId) && !b.isOver) _withPackageItems(b),
  ];

  Booking _withPackageItems(Booking b) {
    final package = b.package;
    if (package == null || b.items.any((i) => i.fromPackage)) return b;
    final sub = subscription(package.id);
    final covered = sub == null
        ? {if (b.items.length == 1) b.items.single.serviceId}
        : {
            for (final i in sub.items)
              if ((i.left ?? sub.left) > 0) i.serviceId,
          };
    var left = package.remainingSessions;
    final items = <BookingItem>[];
    for (final i in b.items) {
      final uses = left > 0 && covered.contains(i.serviceId);
      if (uses) left--;
      items.add(uses ? i.fromSubscription(package.id) : i);
    }
    return b.withItems(items);
  }

  List<Booking> pastBookings() {
    final past = state.past ?? const <Booking>[];
    final refs = {for (final b in past) b.ref};
    return [
        ...past,
        for (final b in state.upcoming ?? const <Booking>[])
          if (b.isOver && !refs.contains(b.ref)) b,
      ].where((b) => b.salonId == salonId).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
  }

  bool get awaitsConfirmation =>
      (state.upcoming ?? const <Booking>[]).any((b) => b.isPending) ||
      packageRequests.any((r) => r.isPending);

  Booking? booking(String ref) => switch ([
    ...?state.upcoming,
    ...?state.past,
    ...state.pendingRatings,
  ].where((b) => b.ref == ref).firstOrNull) {
    null => null,
    final b => _withPackageItems(b),
  };
}
