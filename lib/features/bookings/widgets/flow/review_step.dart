import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/widgets/note_box.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/booking_flow_cubit.dart';
import 'review_details_card.dart';
import 'review_services_card.dart';
import 'review_total_card.dart';

class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<BookingFlowCubit>();
    final t = context.t;
    final f = flow.state;
    final total = f.original?.totalPrice ?? f.quote?.totalPrice;
    final packageServiceIds = f.isReschedule
        ? const <int>[]
        : f.selectedFromPackage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        Text(t.s4, style: AppTextStyles.h2),
        ReviewDetailsCard(draft: f),
        ReviewServicesCard(draft: f),
        if (f.original == null && total != null)
          ReviewTotalCard(total: total, packageServiceIds: packageServiceIds),
        if (packageServiceIds.isNotEmpty)
          NoteBox.text(
            t.pkgBookingNote,
            tone: NoteTone.info,
            icon: AppIcons.info,
          ),
        if (context.store.catalog?.policyHours case final hours?)
          Text(
            t.policy(h: context.fmt.hours(hours)),
            style: AppTextStyles.xsMuted,
          ),
        if (f.error != null) NoteBox.text(f.error!),
      ],
    );
  }
}
