import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/widgets/app_icon_button.dart';
import '../../../../common/widgets/overlay_scaffold.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/booking_flow_cubit.dart';

class BookingFlowTopBar extends StatelessWidget {
  const BookingFlowTopBar({
    super.key,
    required this.onBack,
    required this.onClose,
  });

  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<BookingFlowCubit>();
    final t = context.t;
    final f = flow.state;
    final steps = flow.steps;
    final stepName = switch (f.step) {
      1 => t.s1,
      2 => t.s2,
      3 => t.s3,
      _ => t.s4,
    };
    return OverlayTopBar(
      children: [
        AppIconButton(
          icon: AppIcons.back,
          flipInRtl: true,
          tooltip: t.back,
          onPressed: onBack,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                f.isReschedule ? t.reschTitle : t.bookTitle,
                style: AppTextStyles.bodyBold,
              ),
              if (!flow.isDone)
                Text(
                  '${t.stepOf(a: steps.indexOf(f.step) + 1, b: steps.length)} · $stepName',
                  style: AppTextStyles.xsMuted,
                ),
            ],
          ),
        ),
        AppIconButton(
          icon: AppIcons.close,
          tooltip: t.close,
          onPressed: f.busy ? null : onClose,
        ),
      ],
    );
  }
}
