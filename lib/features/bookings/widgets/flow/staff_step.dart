import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/app_store.dart';
import '../../../../common/widgets/resource_error.dart';
import '../../../../common/widgets/app_icon.dart';
import '../../../../common/widgets/avatar.dart';
import '../../../../common/widgets/option_tile.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/data/models/salon.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/booking_flow_cubit.dart';

class StaffStep extends StatelessWidget {
  const StaffStep({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<BookingFlowCubit>();
    final t = context.t;
    final selected = flow.state.staffId;
    final options = [
      (null, t.any, t.anyD),
      for (final s in context.store.catalog?.staff ?? const <StaffMember>[])
        (s.id, s.name, s.role),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g12,
      children: [
        Text(t.s2, style: AppTextStyles.h2),
        for (final (id, name, role) in options)
          OptionTile(
            selected: selected == id,
            onTap: () => flow.selectStaff(id),
            children: [
              id == null
                  ? const Avatar(
                      background: AppColors.accentSoft,
                      foreground: AppColors.accent,
                      child: AppIcon(AppIcons.bolt, color: AppColors.accent),
                    )
                  : Avatar(child: Text(name.characters.firstOrNull ?? '')),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTextStyles.bodyBold),
                    if (role.isNotEmpty)
                      Text(role, style: AppTextStyles.xsMuted),
                  ],
                ),
              ),
              CheckMark(checked: selected == id, round: true),
            ],
          ),
        if (context.store.resourceError(SalonResource.employees) != null)
          ResourceError(SalonResource.employees, hasData: options.length > 1),
      ],
    );
  }
}
