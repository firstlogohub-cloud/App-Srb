import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';
import '../data/loyalty_models.dart';

enum PointsFilter { all, earned, used }

class LoyaltyState {
  const LoyaltyState({
    this.loading = true,
    this.account,
    this.error,
    this.entries = const [],
    this.nextOffset,
    this.historyLoading = true,
    this.historyError,
    this.historyIncomplete = false,
    this.filter = PointsFilter.all,
  });

  final bool loading;
  final LoyaltyAccount? account;
  final ApiException? error;
  final List<LoyaltyEntry> entries;
  final int? nextOffset;
  final bool historyLoading;
  final ApiException? historyError;
  final bool historyIncomplete;
  final PointsFilter filter;

  List<LoyaltyEntry> get shownEntries => switch (filter) {
    PointsFilter.all => entries,
    PointsFilter.earned => entries.where((e) => e.points > 0).toList(),
    PointsFilter.used => entries.where((e) => e.points < 0).toList(),
  };

  DateTime? get nextExpiry {
    if ((account?.points ?? 0) <= 0) return null;
    final now = DateTime.now();
    final dates = [
      for (final entry in entries)
        if (entry.points > 0)
          if (entry.expiresAt case final expiry? when expiry.isAfter(now))
            expiry,
    ]..sort();
    return dates.firstOrNull;
  }

  LoyaltyState copyWith({
    bool? loading,
    LoyaltyAccount? Function()? account,
    ApiException? Function()? error,
    List<LoyaltyEntry>? entries,
    int? Function()? nextOffset,
    bool? historyLoading,
    ApiException? Function()? historyError,
    bool? historyIncomplete,
    PointsFilter? filter,
  }) => LoyaltyState(
    loading: loading ?? this.loading,
    account: account != null ? account() : this.account,
    error: error != null ? error() : this.error,
    entries: entries ?? this.entries,
    nextOffset: nextOffset != null ? nextOffset() : this.nextOffset,
    historyLoading: historyLoading ?? this.historyLoading,
    historyError: historyError != null ? historyError() : this.historyError,
    historyIncomplete: historyIncomplete ?? this.historyIncomplete,
    filter: filter ?? this.filter,
  );
}

class LoyaltyCubit extends Cubit<LoyaltyState> with SafeEmit {
  LoyaltyCubit(this._store, this._linkId) : super(const LoyaltyState());

  final AppStore _store;
  final int _linkId;

  Future<void> load() => Future.wait([loadAccount(), _loadHistory(0)]);

  Future<void> loadAccount() async {
    emit(state.copyWith(loading: true, error: () => null));
    try {
      final account = await _store.loyaltyDetails(_linkId);
      emit(state.copyWith(loading: false, account: () => account));
    } on ApiException catch (e) {
      emit(state.copyWith(loading: false, error: () => e));
    }
  }

  void show(PointsFilter filter) => emit(state.copyWith(filter: filter));

  Future<void> retryHistory() =>
      _loadHistory(state.entries.isEmpty ? 0 : state.nextOffset);

  Future<void> loadMore() async {
    if (!state.historyLoading) await _loadHistory(state.nextOffset);
  }

  Future<void> _loadHistory(int? offset) async {
    if (offset == null) return;
    emit(state.copyWith(historyLoading: true, historyError: () => null));
    try {
      final page = await _store.loyaltyHistory(_linkId, offset);
      final known = {for (final entry in state.entries) entry.id};
      final next = page.nextOffset;
      emit(
        state.copyWith(
          historyLoading: false,
          entries: [
            ...state.entries,
            for (final entry in page.entries)
              if (!known.contains(entry.id)) entry,
          ],
          nextOffset: () => next != null && next > offset ? next : null,
          historyIncomplete: state.historyIncomplete || !page.isComplete,
        ),
      );
    } on ApiException catch (e) {
      emit(state.copyWith(historyLoading: false, historyError: () => e));
    }
  }
}
