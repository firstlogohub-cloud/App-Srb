import '../../../core/data/app_store.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/formatters.dart';

String salonChoiceLine(
  AppStore store,
  int salonId,
  AppStrings t,
  AppFormatters fmt,
) {
  if (!store.accountLoaded) return '';
  final active = store.activeSubscriptions(salonId);
  final pending = store.pendingSubscriptions(salonId);
  final upcoming = store.upcomingBookings(salonId).length;
  var line = active.isNotEmpty
      ? '${t.stActive} · ${t.visitsLeft(v: fmt.visits(active.fold(0, (a, s) => a + s.left)))}'
      : pending.isNotEmpty
      ? t.pendingNote
      : t.noPkgsT;
  if (upcoming > 0) line += ' · ${t.upcomingCount(upcoming)}';
  return line;
}
