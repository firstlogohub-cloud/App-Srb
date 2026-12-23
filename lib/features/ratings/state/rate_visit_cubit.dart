import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';
import '../data/rating_models.dart';

enum RateVisitStatus { editing, sending, sent }

class RateVisitState {
  const RateVisitState({
    this.status = RateVisitStatus.editing,
    this.stars = 0,
    this.tags = const {},
    this.error,
    this.options,
    this.optionsFailed = false,
    this.pointsAwarded = 0,
  });

  final RateVisitStatus status;
  final int stars;
  final Set<String> tags;
  final String? error;
  final RatingOptions? options;
  final bool optionsFailed;
  final int pointsAwarded;

  RatingGroup? get group => stars == 0 ? null : options?.groupFor(stars);

  bool get busy => status != RateVisitStatus.editing;

  RateVisitState copyWith({
    RateVisitStatus? status,
    int? stars,
    Set<String>? tags,
    String? Function()? error,
    RatingOptions? options,
    bool? optionsFailed,
    int? pointsAwarded,
  }) => RateVisitState(
    status: status ?? this.status,
    stars: stars ?? this.stars,
    tags: tags ?? this.tags,
    error: error != null ? error() : this.error,
    options: options ?? this.options,
    optionsFailed: optionsFailed ?? this.optionsFailed,
    pointsAwarded: pointsAwarded ?? this.pointsAwarded,
  );
}

class RateVisitCubit extends Cubit<RateVisitState> with SafeEmit {
  RateVisitCubit(this._store, this._strings, this._bookingRef, int stars)
    : super(RateVisitState(stars: stars));

  final AppStore _store;
  final AppStrings Function() _strings;
  final String _bookingRef;
  final comment = TextEditingController();

  Future<void> loadOptions() async {
    emit(state.copyWith(optionsFailed: false));
    try {
      emit(state.copyWith(options: await _store.ratingOptions()));
    } on ApiException {
      emit(state.copyWith(optionsFailed: true));
    }
  }

  void pickStars(int stars) {
    if (state.busy) return;
    final options = state.options;
    final sameGroup =
        state.stars > 0 &&
        options?.groupFor(state.stars) == options?.groupFor(stars);
    emit(
      state.copyWith(
        stars: stars,
        tags: sameGroup ? null : const {},
        error: () => null,
      ),
    );
    if (state.optionsFailed) unawaited(loadOptions());
  }

  void toggleTag(String tag) => emit(
    state.copyWith(
      tags: state.tags.contains(tag)
          ? state.tags.difference({tag})
          : {...state.tags, tag},
    ),
  );

  Future<void> send() async {
    if (state.busy) return;
    if (state.stars == 0) {
      return emit(state.copyWith(error: () => _strings().rPick));
    }
    emit(state.copyWith(status: RateVisitStatus.sending, error: () => null));
    try {
      final points = await _store.submitRating(
        _bookingRef,
        RatingRequest(
          stars: state.stars,
          tags: state.tags,
          comment: comment.text.trim(),
        ),
      );
      emit(state.copyWith(status: RateVisitStatus.sent, pointsAwarded: points));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: RateVisitStatus.editing,
          error: () => apiErrorText(_strings(), e),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    comment.dispose();
    return super.close();
  }
}
