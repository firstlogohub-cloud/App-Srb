import 'dart:async';

import '../../../features/bookings/data/booking_models.dart';
import '../../../features/bookings/data/booking_service.dart';
import '../../network/api_exception.dart';
import '../../network/api_response.dart';
import '../booking_attempts.dart';
import '../models/booking.dart';
import 'salon_loading.dart';
import 'store_core.dart';
import 'store_types.dart';

mixin BookingActions on StoreCore, SalonLoading {
  late final _attempts = BookingAttempts(services.storage);
  bool _mutating = false;

  Future<QuoteDto> quote(int salon, List<int> serviceIds) =>
      run(() => services.bookings.quote(salon, serviceIds));

  Future<AvailabilityDto> availability(int salon, AvailabilityQuery query) =>
      run(() => services.bookings.availability(salon, query));

  Future<T> _exclusive<T>(Future<T> Function() action) async {
    if (_mutating) throw const RequestStillRunning();
    _mutating = true;
    try {
      return await action();
    } finally {
      _mutating = false;
    }
  }

  Future<Booking> createBooking(int salon, CreateBookingRequest request) =>
      _exclusive(() => _createBooking(salon, request));

  Future<Booking> _createBooking(
    int salon,
    CreateBookingRequest request,
  ) async {
    final customerId = this.customerId;
    final wanted = BookingAttempt.create(salon, request);
    final earlier = await _attempts.bookings(customerId);
    if (earlier.isEmpty) {
      return _sendAttempt(customerId, salon, request, wanted);
    }
    final same = earlier.where((a) => a.sameRequest(wanted)).firstOrNull;
    if (same?.ref case final ref?) {
      final current = await run(() => services.bookings.details(ref));
      return _received(customerId, same!, current);
    }
    final upcoming = await run(
      () => services.bookings.list(BookingScope.upcoming),
    );
    if (same != null) {
      final found = _findReceived(upcoming, same);
      if (found != null) return _received(customerId, same, found);
      if (!upcoming.isComplete) throw const ApiException.unexpectedFormat();
      return _sendAttempt(
        customerId,
        salon,
        request,
        same.resent(),
        replay: true,
      );
    }
    var earlierFound = false;
    for (final attempt in earlier) {
      if (attempt.ref != null) continue;
      final found = _findReceived(upcoming, attempt);
      if (found == null) continue;
      await _received(customerId, attempt, found);
      earlierFound = true;
    }
    if (earlierFound) throw const EarlierBookingFound();
    if (earlier.any((a) => a.isSettling)) throw const RequestStillRunning();
    return _sendAttempt(customerId, salon, request, wanted);
  }

  BookingDto? _findReceived(
    ResultsResponse<BookingDto> upcoming,
    BookingAttempt attempt,
  ) => upcoming.results
      .where((b) => attempt.matches(b) && !b.toBooking().isOver)
      .firstOrNull;

  Future<Booking> _received(
    int customerId,
    BookingAttempt attempt,
    BookingDto dto,
  ) async {
    if (dto.status == BookingStatus.unknown) {
      await _attempts.saveBooking(customerId, attempt.received(dto.ref));
    } else {
      await _attempts.clearBooking(customerId, attempt);
    }
    return _apply(dto.toBooking());
  }

  Future<Booking> _sendAttempt(
    int customerId,
    int salon,
    CreateBookingRequest request,
    BookingAttempt attempt, {
    bool replay = false,
  }) async {
    await _attempts.saveBooking(customerId, attempt);
    final BookingDto dto;
    try {
      dto = await _guardMutation(
        () => services.bookings.create(
          salon,
          request,
          idempotencyKey: attempt.key,
        ),
      );
    } on ApiException catch (e) {
      if (e.isFinalRejection && !replay) {
        await _attempts.clearBooking(customerId, attempt);
      } else if (e.isBusinessRejection && replay) {
        return _reconcileRejectedReplay(customerId, attempt, e);
      }
      rethrow;
    }
    try {
      return await _received(customerId, attempt, dto);
    } on AttemptNotSaved {
      return _apply(dto.toBooking());
    }
  }

  Future<Booking> _reconcileRejectedReplay(
    int customerId,
    BookingAttempt attempt,
    ApiException rejection,
  ) async {
    final upcoming = await run(
      () => services.bookings.list(BookingScope.upcoming),
    );
    final found = _findReceived(upcoming, attempt);
    if (found != null) return _received(customerId, attempt, found);
    if (upcoming.isComplete) {
      await _attempts.clearBooking(customerId, attempt);
    }
    throw rejection;
  }

  Future<Booking> rescheduleBooking(
    Booking original,
    RescheduleRequest request,
  ) => _exclusive(() => _rescheduleBooking(original, request));

  Future<Booking> _rescheduleBooking(
    Booking original,
    RescheduleRequest request,
  ) async {
    final customerId = this.customerId;
    final ref = original.ref;
    final wanted = RescheduleAttempt.create(request);
    final earlier = await _attempts.reschedule(customerId, ref);
    if (earlier != null) {
      final current = await run(() => services.bookings.details(ref));
      final received = earlier.isAppliedTo(current);
      if (earlier.sameRequest(wanted) && received) {
        await _attempts.clearReschedule(customerId, ref);
        return _apply(current.toBooking());
      }
      if (!received && earlier.isSettling) throw const RequestStillRunning();
    }
    await _attempts.saveReschedule(customerId, ref, wanted);
    try {
      final dto = await _guardMutation(
        () => services.bookings.reschedule(ref, request),
        recover: () => _receivedBooking(
          ref,
          (b) => wanted.isAppliedTo(b) && original.at != request.start,
        ),
      );
      await _attempts.clearReschedule(customerId, ref);
      return _apply(dto.toBooking());
    } on ApiException catch (e) {
      if (e.isFinalRejection) {
        await _attempts.clearReschedule(customerId, ref);
      }
      rethrow;
    }
  }

  Future<CancelPreviewDto> cancelPreview(String ref) =>
      run(() => services.bookings.cancelPreview(ref));

  Future<BookingDto> cancelBooking(String ref) =>
      _exclusive(() => _cancelBooking(ref));

  Future<BookingDto> _cancelBooking(String ref) async {
    final dto = await _guardMutation(
      () => services.bookings.cancel(ref),
      recover: () =>
          _receivedBooking(ref, (b) => b.status == BookingStatus.cancelled),
    );
    if (dto.status == BookingStatus.cancelled) await _forgetAttempts(dto);
    _apply(dto.toBooking());
    return dto;
  }

  Future<void> _forgetAttempts(BookingDto booking) async {
    try {
      final customerId = this.customerId;
      for (final attempt in await _attempts.bookings(customerId)) {
        if (attempt.matches(booking)) {
          await _attempts.clearBooking(customerId, attempt);
        }
      }
    } on ApiException {
      return;
    }
  }

  Future<BookingDto?> _receivedBooking(
    String ref,
    bool Function(BookingDto) applied,
  ) async {
    try {
      final booking = await run(() => services.bookings.details(ref));
      return applied(booking) ? booking : null;
    } on ApiException {
      return null;
    }
  }

  Future<BookingDto> _guardMutation(
    Future<BookingDto> Function() action, {
    Future<BookingDto?> Function()? recover,
  }) async {
    try {
      return await run(action);
    } on ApiException catch (e) {
      final uncertain =
          e.outcomeUnknown || e.code == ApiErrorCode.cancelNotAllowed;
      final recovered = uncertain ? await recover?.call() : null;
      if (recovered != null) return recovered;
      unawaited(refreshAccount());
      rethrow;
    }
  }

  Booking _apply(Booking booking) {
    final others = (state.upcoming ?? const <Booking>[]).where(
      (b) => b.ref != booking.ref,
    );
    if (!booking.isOver) {
      emit(
        state.copyWith(
          upcoming: [...others, booking]..sort((a, b) => a.at.compareTo(b.at)),
        ),
      );
    } else {
      emit(
        state.copyWith(
          upcoming: others.toList(),
          past: [
            booking,
            ...(state.past ?? const <Booking>[]).where(
              (b) => b.ref != booking.ref,
            ),
          ],
        ),
      );
    }
    unawaited(refreshAccount());
    return booking;
  }
}
