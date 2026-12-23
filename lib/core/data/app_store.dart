import '../pending/pending_backend.dart';
import 'app_services.dart';
import 'store/account_queries.dart';
import 'store/booking_actions.dart';
import 'store/package_actions.dart';
import 'store/pending_actions.dart';
import 'store/profile_actions.dart';
import 'store/rating_actions.dart';
import 'store/salon_loading.dart';
import 'store/session_actions.dart';
import 'store/store_core.dart';
import 'store/store_types.dart';
import 'store/tab_actions.dart';
import 'store/notification_actions.dart';
import 'store/push_actions.dart';

export 'app_state.dart';
export 'store/store_types.dart';

class AppStore extends StoreCore
    with
        TabActions,
        PendingActions,
        ProfileActions,
        AccountQueries,
        NotificationActions,
        PushActions,
        SalonLoading,
        RatingActions,
        BookingActions,
        PackageActions,
        SessionActions {
  AppStore(
    AppServices services, {
    PendingBackend pending = const AwaitingBackend(),
  }) : super(services, pending) {
    services.session.onExpired = () {
      clearSession();
      onSessionExpired?.call();
    };
    services.session.onSaveFailed = () =>
        onNotice?.call(AppNotice.signInNotSaved);
  }

  static DateTime dayStart(int offset) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + offset);
  }

  static int dayOffset(DateTime ts) {
    final n = DateTime.now();
    return DateTime.utc(
      ts.year,
      ts.month,
      ts.day,
    ).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
  }
}
