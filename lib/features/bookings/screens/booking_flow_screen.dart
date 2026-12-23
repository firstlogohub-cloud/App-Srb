import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/widgets/overlay_scaffold.dart';
import '../../../common/widgets/steps_indicator.dart';
import '../../../core/data/models/booking_draft.dart';
import '../../../core/state/app_scope.dart';
import '../../../routing/app_routes.dart';
import '../state/booking_flow_cubit.dart';
import '../widgets/flow/booking_done_step.dart';
import '../widgets/flow/booking_flow_footer.dart';
import '../widgets/flow/booking_flow_top_bar.dart';
import '../widgets/flow/date_time_step.dart';
import '../widgets/flow/review_step.dart';
import '../widgets/flow/service_step.dart';
import '../widgets/flow/staff_step.dart';

class BookingFlowScreen extends StatelessWidget {
  const BookingFlowScreen({super.key, required this.args});

  final BookingFlowArgs args;

  BookingFlowCubit _create(BuildContext context) {
    final store = context.readStore;
    final ref = args.rescheduleRef;
    final booking = ref == null ? null : store.booking(ref);
    return booking != null
        ? BookingFlowCubit.reschedule(store, context.liveStrings, booking)
        : BookingFlowCubit.create(
            store,
            context.liveStrings,
            preselectedServiceId: args.preselectedServiceId,
          );
  }

  void _close(BuildContext context) => Navigator.of(context).pop();

  void _back(BuildContext context) {
    if (context.read<BookingFlowCubit>().back()) _close(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: _create,
      child: BlocBuilder<BookingFlowCubit, BookingDraft>(
        builder: (context, draft) {
          final flow = context.read<BookingFlowCubit>();
          final steps = flow.steps;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _back(context);
            },
            child: OverlayScaffold(
              bodyKey: ValueKey(draft.step),
              bodyPadding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              topBar: BookingFlowTopBar(
                onBack: () => _back(context),
                onClose: () => _close(context),
              ),
              belowTopBar: flow.isDone
                  ? null
                  : StepsIndicator(
                      total: steps.length,
                      done: steps.where((n) => n <= draft.step).length,
                    ),
              body: switch (draft.step) {
                1 => const ServiceStep(),
                2 => const StaffStep(),
                3 => const DateTimeStep(),
                4 => const ReviewStep(),
                _ => const BookingDoneStep(),
              },
              footer: flow.isDone ? null : const BookingFlowFooter(),
            ),
          );
        },
      ),
    );
  }
}
