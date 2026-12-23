import '../../../common/widgets/status_badge.dart';
import '../../../core/data/models/booking.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/formatters.dart';

class BookingView {
  BookingView._({
    required this.ref,
    required this.at,
    required this.weekday,
    required this.day,
    required this.month,
    required this.time,
    required this.whenFull,
    required this.names,
    required this.staff,
    required this.staffLine,
    required this.payLine,
    required this.items,
    required this.badge,
    required this.tone,
    required this.isUpcoming,
    required this.canCancel,
    required this.canReschedule,
    required this.firstServiceId,
    required this.ratingReward,
  });

  factory BookingView.of(Booking b, AppStrings t, AppFormatters fmt) {
    final fromPackage = b.items.where((i) => i.fromPackage).length;
    final paid = fromPackage == 0
        ? b.totalPrice
        : b.items
              .where((i) => !i.fromPackage)
              .fold<double>(0, (sum, i) => sum + i.price);
    return BookingView._(
      ref: b.ref,
      at: b.at,
      weekday: fmt.weekdayShort(b.at),
      day: '${b.at.day}',
      month: fmt.monthShort(b.at),
      time: fmt.time(b.at),
      whenFull: fmt.fullWhen(b.at),
      names: b.items.map((i) => i.name).join(fmt.listSeparator),
      staff: b.staffName.isEmpty ? '—' : b.staffName,
      staffLine: b.staffName.isEmpty ? '' : '${t.staffL}: ${b.staffName}',
      payLine: [
        if (fromPackage > 0) '${t.deduct}: ${fmt.visits(fromPackage)}',
        if (paid > 0 || fromPackage == 0) '${t.atSalon}: ${fmt.money(paid)}',
      ].join(' · '),
      items: [
        for (final i in b.items)
          (i.name, i.fromPackage ? t.deduct : fmt.money(i.price)),
      ],
      badge: switch (b.status) {
        BookingStatus.pending => t.bPending,
        BookingStatus.confirmed => t.confirmed,
        BookingStatus.rejected => t.bRejected,
        BookingStatus.cancelled => b.forfeited ? t.bForfeit : t.bCancelled,
        BookingStatus.completed => t.bCompleted,
        BookingStatus.unknown => t.bUnknown,
      },
      tone: switch (b.status) {
        BookingStatus.pending => BadgeTone.wait,
        BookingStatus.confirmed => BadgeTone.ok,
        BookingStatus.rejected => BadgeTone.red,
        BookingStatus.cancelled when b.forfeited => BadgeTone.red,
        _ => BadgeTone.mute,
      },
      isUpcoming: b.isUpcoming,
      canCancel: b.canCancel,
      canReschedule: b.canReschedule,
      firstServiceId: b.items.firstOrNull?.serviceId,
      ratingReward: b.ratingReward,
    );
  }

  final String ref;
  final DateTime at;
  final String weekday;
  final String day;
  final String month;
  final String time;
  final String whenFull;
  final String names;
  final String staff;
  final String staffLine;
  final String payLine;

  final List<(String, String)> items;
  final String badge;
  final BadgeTone tone;
  final bool isUpcoming;
  final bool canCancel;
  final bool canReschedule;
  final int? firstServiceId;
  final int ratingReward;
}
