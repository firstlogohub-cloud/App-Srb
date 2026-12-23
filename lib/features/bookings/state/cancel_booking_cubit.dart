import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/data/models/booking.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';
import '../data/booking_models.dart';

class CancelBookingState {
  const CancelBookingState({
    this.loading = true,
    this.cancelling = false,
    this.preview,
    this.error,
    this.cancelled,
  });

  final bool loading;
  final bool cancelling;
  final CancelPreviewDto? preview;
  final String? error;
  final BookingDto? cancelled;

  CancelBookingState copyWith({
    bool? loading,
    bool? cancelling,
    CancelPreviewDto? preview,
    String? Function()? error,
    BookingDto? cancelled,
  }) => CancelBookingState(
    loading: loading ?? this.loading,
    cancelling: cancelling ?? this.cancelling,
    preview: preview ?? this.preview,
    error: error != null ? error() : this.error,
    cancelled: cancelled ?? this.cancelled,
  );
}

class CancelBookingCubit extends Cubit<CancelBookingState> with SafeEmit {
  CancelBookingCubit(this._store, this._strings, this._bookingRef)
    : super(const CancelBookingState());

  final AppStore _store;
  final AppStrings Function() _strings;
  final String _bookingRef;

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: () => null));
    try {
      final preview = await _store.cancelPreview(_bookingRef);
      emit(state.copyWith(loading: false, preview: preview));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          loading: false,
          error: () => apiErrorText(_strings(), e),
        ),
      );
    }
  }

  Future<void> cancel() async {
    if (state.cancelling) return;
    emit(state.copyWith(cancelling: true, error: () => null));
    try {
      final result = await _store.cancelBooking(_bookingRef);
      if (result.status == BookingStatus.cancelled) {
        emit(state.copyWith(cancelled: result));
      } else {
        _fail(_strings().genericErr);
      }
    } on ApiException catch (e) {
      _fail(apiErrorText(_strings(), e));
    }
  }

  void _fail(String message) =>
      emit(state.copyWith(cancelling: false, error: () => message));
}
