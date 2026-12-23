import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';
import '../data/notification_models.dart';

class NotificationsState {
  const NotificationsState({
    this.items = const [],
    this.loading = true,
    this.loadingMore = false,
    this.error,
    this.nextBeforeId,
  });

  final List<AppNotification> items;
  final bool loading;
  final bool loadingMore;
  final ApiException? error;
  final int? nextBeforeId;

  NotificationsState copyWith({
    List<AppNotification>? items,
    bool? loading,
    bool? loadingMore,
    ApiException? Function()? error,
    int? Function()? nextBeforeId,
  }) => NotificationsState(
    items: items ?? this.items,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    error: error != null ? error() : this.error,
    nextBeforeId: nextBeforeId != null ? nextBeforeId() : this.nextBeforeId,
  );
}

class NotificationsCubit extends Cubit<NotificationsState> with SafeEmit {
  NotificationsCubit(this._store) : super(const NotificationsState());

  final AppStore _store;

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: () => null));
    try {
      final page = await _store.notificationsPage(null);
      emit(
        NotificationsState(
          items: page.items,
          loading: false,
          nextBeforeId: page.nextBeforeId,
        ),
      );
      unawaited(_store.markNotificationsRead());
    } on ApiException catch (e) {
      emit(state.copyWith(loading: false, error: () => e));
    }
  }

  Future<void> loadMore() async {
    final before = state.nextBeforeId;
    if (before == null || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true, error: () => null));
    try {
      final page = await _store.notificationsPage(before);
      final known = {for (final item in state.items) item.id};
      emit(
        state.copyWith(
          loadingMore: false,
          items: [
            ...state.items,
            for (final item in page.items)
              if (!known.contains(item.id)) item,
          ],
          nextBeforeId: () => page.nextBeforeId,
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(loadingMore: false, error: () => e));
    }
  }
}
