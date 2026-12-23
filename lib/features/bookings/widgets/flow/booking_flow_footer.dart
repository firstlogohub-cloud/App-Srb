import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/overlay_scaffold.dart';
import '../../../../core/data/models/booking_draft.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/booking_flow_cubit.dart';

class BookingFlowFooter extends StatelessWidget {
  const BookingFlowFooter({super.key});

  String _summary(BuildContext context, BookingDraft f) {
    final t = context.t;
    final fmt = context.fmt;
    if (f.isReschedule) {
      return f.time != null
          ? '${fmt.time(f.time!)} · ${fmt.weekdayDayMonth(f.time!)}'
          : t.s3;
    }
    if (f.selected.isEmpty) return t.pickSvcFirst;
    final catalog = context.store.catalog;
    final visits = f.selectedFromPackage.length;
    final due =
        f.quote?.totalPrice ??
        f.selected.fold<double>(
          0,
          (sum, id) => sum + (catalog?.service(id)?.price ?? 0),
        );
    return [
      if (visits > 0) '${t.fromPkg}: ${fmt.visits(visits)}',
      '${fmt.money(due)} ${t.dueAtSalon}',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<BookingFlowCubit>();
    final t = context.t;
    final f = flow.state;
    return OverlayFooter(
      children: [
        Expanded(
          child: Text(_summary(context, f), style: AppTextStyles.smallSemi),
        ),
        AppButton(
          label: f.step == 4
              ? (f.isReschedule ? t.confirmNew : t.confirm)
              : t.next,
          expand: false,
          minWidth: 150,
          loading: f.busy,
          onPressed: flow.canContinue ? flow.next : null,
        ),
      ],
    );
  }
}
