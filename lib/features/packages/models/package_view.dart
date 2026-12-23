import '../../../common/widgets/package_usage_list.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/data/models/subscription.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/formatters.dart';

class PackageView {
  PackageView._({
    required this.id,
    required this.name,
    required this.badge,
    required this.tone,
    required this.state,
    required this.summary,
    required this.statusLine,
    required this.items,
    required this.pendingText,
    required this.price,
    required this.firstAvailableServiceId,
    required this.nextBookingRef,
    required this.nextBookingLine,
  });

  factory PackageView.of(Subscription x, AppStrings t, AppFormatters fmt) {
    final end = x.expiresAt;
    final pending =
        x.state == SubscriptionState.pending ||
        x.state == SubscriptionState.rejected;
    final price = x.price == null ? t.notSet : fmt.money(x.price!);
    return PackageView._(
      id: x.id,
      name: x.name,
      badge: switch (x.state) {
        SubscriptionState.active => t.stActive,
        SubscriptionState.confirmed => t.stConfirmed,
        SubscriptionState.pending => t.stPending,
        SubscriptionState.rejected => t.bRejected,
        SubscriptionState.expired => t.stExpired,
        SubscriptionState.done => t.stDone,
        SubscriptionState.cancelled => t.stCancelled,
        SubscriptionState.unknown => t.bUnknown,
      },
      tone: switch (x.state) {
        SubscriptionState.active || SubscriptionState.confirmed => BadgeTone.ok,
        SubscriptionState.pending => BadgeTone.wait,
        SubscriptionState.rejected => BadgeTone.red,
        _ => BadgeTone.mute,
      },
      state: x.state,
      summary: pending
          ? (x.total > 0 ? fmt.visits(x.total) : price)
          : t.visitsLeftOf(v: fmt.visits(x.left), b: x.total),
      statusLine: pending
          ? '${t.orderRef} ${x.orderRef ?? ''} · $price'
          : x.state == SubscriptionState.confirmed
          ? [
              if (x.requestId case final id?) '${t.orderRef} $id',
              t.pkgAtCashier,
            ].join(' · ')
          : end == null
          ? t.neverExpires
          : '${x.state == SubscriptionState.expired ? t.endedOn : t.endsOn} ${fmt.shortDate(end)}',
      items: [
        for (final i in x.items)
          PackageUsageItem(
            name: i.name,
            text: switch ((i.left, i.total)) {
              (_, final total?) when pending => '$total',
              (final left?, final total?) => t.leftOf(a: left, b: total),
              _ => '',
            },
            fraction: pending
                ? 0
                : _fraction(i.left ?? x.left, i.total ?? x.total),
          ),
      ],
      pendingText: t.pendingNoteD(a: price),
      price: price,
      firstAvailableServiceId: x.items
          .where((i) => (i.left ?? x.left) > 0)
          .firstOrNull
          ?.serviceId,
      nextBookingRef: x.nextBookingRef,
      nextBookingLine: switch (x.nextBookingAt) {
        null => null,
        final at => fmt.fullWhen(at),
      },
    );
  }

  static double _fraction(int left, int total) =>
      total <= 0 ? 0 : (left / total).clamp(0, 1);

  final String id;
  final String name;
  final String badge;
  final BadgeTone tone;
  final SubscriptionState state;

  final String summary;

  final String statusLine;
  final List<PackageUsageItem> items;
  final String pendingText;
  final String price;
  final int? firstAvailableServiceId;
  final String? nextBookingRef;
  final String? nextBookingLine;

  bool get isPending => state == SubscriptionState.pending;

  bool get isActive => state == SubscriptionState.active;
}
