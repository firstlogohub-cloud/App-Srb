import '../../../features/notifications/data/notification_models.dart';
import '../../network/api_exception.dart';
import 'store_core.dart';

mixin NotificationActions on StoreCore {
  int _countLoad = 0;

  int get unreadNotifications => state.unreadNotifications;

  Future<void> loadNotificationCount() async {
    final load = ++_countLoad;
    try {
      final page = await run(() => services.notifications.page(limit: 1));
      if (load == _countLoad) {
        emit(state.copyWith(unreadNotifications: page.unreadCount));
      }
    } on ApiException {
      return;
    }
  }

  Future<NotificationsPage> notificationsPage(int? beforeId) =>
      run(() => services.notifications.page(beforeId: beforeId));

  Future<void> markNotificationsRead() async {
    if (unreadNotifications == 0) return;
    _countLoad++;
    try {
      final unread = await run(services.notifications.markAllRead);
      emit(state.copyWith(unreadNotifications: unread));
    } on ApiException {
      return;
    }
  }
}
