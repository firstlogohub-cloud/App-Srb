import 'dart:async';

import '../../../features/ratings/data/rating_models.dart';
import '../../network/api_exception.dart';
import '../models/booking.dart';
import '../models/booking_rating.dart';
import 'account_queries.dart';
import 'salon_loading.dart';
import 'store_core.dart';

mixin RatingActions on StoreCore, AccountQueries, SalonLoading {
  static const _promptWindow = Duration(days: 30);

  BookingRating? ratingOf(String ref) => booking(ref)?.rating;

  Booking? get visitToRate =>
      [
            ...state.pendingRatings.where((b) => b.salonId == salonId),
            ...pastBookings().where(
              (b) =>
                  b.canRate && DateTime.now().difference(b.at) < _promptWindow,
            ),
          ]
          .where(
            (b) =>
                ratingOf(b.ref) == null &&
                !state.hiddenRatePrompts.contains(b.ref),
          )
          .firstOrNull;

  bool rewardsRatings(int linkId) => [
    ...state.pendingRatings,
    ...?state.upcoming,
    ...?state.past,
  ].any((b) => b.salonId == linkId && b.ratingReward > 0);

  void hideRatePrompt(String ref) => emit(
    state.copyWith(hiddenRatePrompts: {...state.hiddenRatePrompts, ref}),
  );

  Future<RatingOptions> ratingOptions() => run(services.ratings.options);

  Future<int> submitRating(String ref, RatingRequest request) async {
    try {
      final receipt = await run(() => services.ratings.submit(ref, request));
      _applyRating(ref, receipt.rating, balance: receipt.balance);
      return receipt.pointsAwarded;
    } on ApiException catch (e) {
      if (e.outcomeUnknown || e.code == ApiErrorCode.alreadyRated) {
        final saved = await _savedRating(ref);
        if (saved != null) {
          _applyRating(ref, saved);
          if (saved.stars == request.stars &&
              saved.comment == request.comment) {
            return saved.pointsAwarded;
          }
        }
      } else if (e.code == ApiErrorCode.notRateable) {
        _reload();
      }
      rethrow;
    }
  }

  Future<BookingRatingDto?> _savedRating(String ref) async {
    try {
      return (await run(() => services.bookings.details(ref))).rating;
    } on ApiException {
      return null;
    }
  }

  void _applyRating(String ref, BookingRatingDto rating, {int? balance}) {
    final linkId = booking(ref)?.salonId;
    List<Booking>? rated(List<Booking>? bookings) => bookings
        ?.map((b) => b.ref == ref ? b.rated(rating.toRating()) : b)
        .toList();
    emit(
      state.copyWith(
        upcoming: rated(state.upcoming),
        past: rated(state.past),
        pendingRatings: rated(state.pendingRatings),
        loyalty: balance == null
            ? null
            : state.loyalty
                  ?.map((a) => a.linkId == linkId ? a.withPoints(balance) : a)
                  .toList(),
      ),
    );
    _reload();
  }

  void _reload() {
    unawaited(refreshAccount());
    unawaited(loadPendingRatings());
    unawaited(loadLoyalty());
  }
}
