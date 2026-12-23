import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/data/models/booking.dart';
import '../../../core/data/models/booking_draft.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';
import '../data/booking_models.dart';

class BookingFlowCubit extends Cubit<BookingDraft> with SafeEmit {
  BookingFlowCubit.create(
    this._store,
    this._strings, {
    int? preselectedServiceId,
  }) : _salonId = _store.salonId!,
       super(
         BookingDraft(
           mode: BookingMode.create,
           step: 1,
           selected: [
             if (_store.catalog?.service(preselectedServiceId ?? -1) != null)
               preselectedServiceId!,
           ],
           packageServiceIds: _store.packageServiceIds(),
         ),
       );

  BookingFlowCubit.reschedule(this._store, this._strings, Booking booking)
    : _salonId = booking.salonId,
      super(
        BookingDraft(
          mode: BookingMode.reschedule,
          step: 3,
          selected: [for (final item in booking.items) item.serviceId],
          staffId: booking.staffId,
          day: AppStore.dayOffset(booking.at).clamp(0, _horizon),
          original: booking,
        ),
      ) {
    loadSlots();
  }

  static const _horizon = 60;

  final AppStore _store;
  final AppStrings Function() _strings;
  final int _salonId;
  int _slotsRequest = 0;

  int get maxDay => lastDay(_store, state);

  static bool isLimited(int lastDay) => lastDay < _horizon;

  static int lastDay(AppStore store, BookingDraft draft) {
    var limit = _horizon;
    for (final id in draft.selectedFromPackage) {
      final expiry = store.balance(id).maxExpiry;
      if (expiry != null) limit = min(limit, AppStore.dayOffset(expiry));
    }
    return max(0, limit);
  }

  List<int> get steps => state.isReschedule ? const [3, 4] : const [1, 2, 3, 4];

  bool get isDone => state.step == 5;

  bool get canContinue =>
      !state.busy &&
      !(state.step == 1 && state.selected.isEmpty) &&
      !(state.step == 3 && state.time == null);

  void _edit(BookingDraft draft) {
    if (state.busy) return;
    emit(draft);
  }

  void toggleService(int id) => _edit(
    state.copyWith(
      selected: state.selected.contains(id)
          ? state.selected.where((x) => x != id).toList()
          : [...state.selected, id],
      error: () => null,
      quote: () => null,
      time: () => null,
    ),
  );

  void selectStaff(int? id) =>
      _edit(state.copyWith(staffId: () => id, time: () => null));

  void selectDay(int day) {
    if (state.busy) return;
    _edit(state.copyWith(day: day, time: () => null, error: () => null));
    loadSlots();
  }

  void selectTime(DateTime time) =>
      _edit(state.copyWith(time: () => time, error: () => null));

  bool back() {
    final f = state;
    if (f.busy) return false;
    if (f.step == 5 || f.step == 1 || (f.isReschedule && f.step == 3)) {
      return true;
    }
    emit(f.copyWith(step: f.step - 1, error: () => null));
    if (state.step == 3) loadSlots();
    return false;
  }

  Future<void> loadSlots() async {
    final request = ++_slotsRequest;
    final f = state;
    emit(
      f.copyWith(
        loadingSlots: true,
        slotsError: () => null,
        availability: () => null,
      ),
    );
    try {
      final availability = await _store.availability(
        _salonId,
        AvailabilityQuery(
          date: AppStore.dayStart(f.day),
          serviceIds: f.selected,
          employeeId: f.staffId,
        ),
      );
      if (request != _slotsRequest) return;
      final stillFree = availability.slots.any((s) => s.time == state.time);
      emit(
        state.copyWith(
          loadingSlots: false,
          availability: () => availability,
          time: stillFree ? null : () => null,
        ),
      );
    } on ApiException catch (e) {
      if (request != _slotsRequest) return;
      emit(
        state.copyWith(
          loadingSlots: false,
          time: () => null,
          slotsError: () => apiErrorText(_strings(), e),
        ),
      );
    }
  }

  Future<void> next() async {
    final f = state;
    if (!canContinue) return;
    switch (f.step) {
      case 1:
        await _loadQuote();
      case 2:
        emit(f.copyWith(step: 3, error: () => null, day: min(f.day, maxDay)));
        await loadSlots();
      case 3:
        if (!f.loadingSlots) emit(f.copyWith(step: 4, error: () => null));
      case 4:
        await _finish();
    }
  }

  Future<void> _loadQuote() async {
    emit(state.copyWith(busy: true, error: () => null));
    try {
      final quote = await _store.quote(_salonId, state.selected);
      emit(state.copyWith(busy: false, step: 2, quote: () => quote));
    } on ApiException catch (e) {
      emit(
        state.copyWith(busy: false, error: () => apiErrorText(_strings(), e)),
      );
    }
  }

  Future<void> _finish() async {
    final f = state;
    emit(f.copyWith(busy: true, error: () => null));
    try {
      final booking = f.isReschedule
          ? await _store.rescheduleBooking(
              f.original!,
              RescheduleRequest(start: f.time!, employeeId: f.staffId),
            )
          : await _store.createBooking(
              _salonId,
              CreateBookingRequest(
                serviceIds: f.selected,
                start: f.time!,
                employeeId: f.staffId,
              ),
            );
      emit(state.copyWith(busy: false, step: 5, done: booking));
    } on ApiException catch (e) {
      _onFinishFailed(e);
    }
  }

  void _onFinishFailed(ApiException e) {
    final t = _strings();
    final pickAnotherTime = const {
      ApiErrorCode.slotUnavailable,
      ApiErrorCode.branchClosed,
      ApiErrorCode.employeeUnavailable,
      ApiErrorCode.invalidDate,
    }.contains(e.code);
    if (pickAnotherTime) {
      emit(
        state.copyWith(
          busy: false,
          step: 3,
          time: () => null,
          error: () => e.code == ApiErrorCode.slotUnavailable
              ? t.slotTaken
              : apiErrorText(t, e),
        ),
      );
      loadSlots();
      return;
    }
    emit(
      state.copyWith(
        busy: false,
        error: () => e.outcomeUnknown
            ? (state.isReschedule ? t.reschUnknown : t.outcomeUnknown)
            : apiErrorText(t, e),
      ),
    );
  }
}
