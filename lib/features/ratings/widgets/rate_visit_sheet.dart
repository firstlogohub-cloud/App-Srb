import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_chip.dart';
import '../../../common/widgets/app_sheet.dart';
import '../../../common/widgets/app_text_field.dart';
import '../../../common/widgets/error_text.dart';
import '../../../common/widgets/labeled_section.dart';
import '../../../common/widgets/skeleton.dart';
import '../../../common/widgets/star_rating.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../bookings/models/booking_view.dart';
import '../data/rating_models.dart';
import '../state/rate_visit_cubit.dart';

void showRateVisitSheet(BuildContext context, String ref, {int stars = 0}) =>
    showAppSheet<void>(
      context,
      (_) => RateVisitSheet(bookingRef: ref, stars: stars),
    );

class RateVisitSheet extends StatelessWidget {
  const RateVisitSheet({super.key, required this.bookingRef, this.stars = 0});

  final String bookingRef;
  final int stars;

  void _onSent(BuildContext context, int points) {
    final t = context.readT;
    context.showToast(points > 0 ? t.rThanksBonus(p: points) : t.rThanks);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final booking = context.store.booking(bookingRef);
    if (booking == null) return AppSheet(children: [Text(t.bookingGone)]);
    final bonus = booking.ratingReward;
    return BlocProvider(
      create: (context) => RateVisitCubit(
        context.readStore,
        context.liveStrings,
        bookingRef,
        stars,
      )..loadOptions(),
      child: BlocConsumer<RateVisitCubit, RateVisitState>(
        listenWhen: (before, now) =>
            before.status != now.status && now.status == RateVisitStatus.sent,
        listener: (context, state) => _onSent(context, state.pointsAwarded),
        builder: (context, state) {
          final cubit = context.read<RateVisitCubit>();
          return PopScope(
            canPop: state.status != RateVisitStatus.sending,
            child: AppSheet(
              children: [
                _VisitSummary(BookingView.of(booking, t, context.fmt)),
                _Stars(stars: state.stars, onPicked: cubit.pickStars),
                if (state.stars > 0 &&
                    state.options == null &&
                    !state.optionsFailed)
                  const Skeleton(height: 88),
                if (state.group case final group? when group.tags.isNotEmpty)
                  _Tags(
                    group: group,
                    selected: state.tags,
                    onToggle: cubit.toggleTag,
                  ),
                LabeledSection(
                  label: t.rComment,
                  children: [
                    AppTextField(
                      controller: cubit.comment,
                      hint: t.rCommentPh,
                      multiline: true,
                      maxLength:
                          state.options?.maxComment ??
                          RatingOptions.defaultMaxComment,
                    ),
                  ],
                ),
                if (state.error case final error?) ErrorText(error),
                AppButton(
                  label: t.rSend,
                  loading: state.busy,
                  onPressed: () => unawaited(cubit.send()),
                ),
                if (bonus > 0)
                  Text(
                    t.rateBonus(p: bonus),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.xsAccent,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VisitSummary extends StatelessWidget {
  const _VisitSummary(this.booking);

  final BookingView booking;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimensions.g4,
      children: [
        Text(context.t.rateT, style: AppTextStyles.h2),
        Text(
          '${booking.whenFull} · ${booking.names}',
          textAlign: TextAlign.center,
          style: AppTextStyles.smallMuted,
        ),
        if (booking.staffLine.isNotEmpty)
          Text(booking.staffLine, style: AppTextStyles.xsMuted),
      ],
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.stars, required this.onPicked});

  final int stars;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppDimensions.g8,
      children: [
        StarPicker(stars: stars, onPicked: onPicked),
        if (stars > 0)
          Text(
            context.t.starWord(stars),
            style: AppTextStyles.bodyBold.copyWith(color: AppColors.brand),
          ),
      ],
    );
  }
}

class _Tags extends StatelessWidget {
  const _Tags({
    required this.group,
    required this.selected,
    required this.onToggle,
  });

  final RatingGroup group;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return LabeledSection(
      label: group.title,
      children: [
        Wrap(
          spacing: AppDimensions.g8,
          runSpacing: AppDimensions.g8,
          children: [
            for (final tag in group.tags)
              AppChip(
                label: tag.label,
                selected: selected.contains(tag.code),
                onTap: () => onToggle(tag.code),
              ),
          ],
        ),
      ],
    );
  }
}
