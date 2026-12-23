import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/data/app_store.dart';
import '../../../../common/widgets/resource_error.dart';
import '../../../../common/widgets/labeled_section.dart';
import '../../../../common/widgets/status_badge.dart';
import '../../../../common/widgets/empty_state.dart';
import '../../../../common/widgets/note_box.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/data/models/salon.dart';
import '../../../../core/state/app_scope.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../state/booking_flow_cubit.dart';
import 'service_option_tile.dart';

class ServiceStep extends StatelessWidget {
  const ServiceStep({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<BookingFlowCubit>();
    final t = context.t;
    final fmt = context.fmt;
    final store = context.store;
    final f = flow.state;
    final services = store.catalog?.services ?? const <SalonService>[];
    final fromPkg = services
        .where((s) => f.packageServiceIds.contains(s.id))
        .toList();
    final others = services
        .where((s) => !f.packageServiceIds.contains(s.id))
        .toList();
    String leftOf(SalonService service) {
      final balance = store.balance(service.id);
      return t.leftOf(a: balance.left, b: balance.total);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.g16,
      children: [
        Text(t.s1, style: AppTextStyles.h2),
        if (fromPkg.isNotEmpty)
          LabeledSection(
            label: t.fromPkg,
            children: [
              for (final s in fromPkg)
                ServiceOptionTile(
                  name: s.name,
                  details: '${s.minutes} ${t.min} · ${leftOf(s)}',
                  selected: f.selected.contains(s.id),
                  trailing: StatusBadge(t.fromPkgTag),
                  onTap: () => flow.toggleService(s.id),
                ),
            ],
          ),
        if (others.isNotEmpty)
          LabeledSection(
            label: fromPkg.isNotEmpty ? t.otherSvcs : t.svcs,
            children: [
              for (final s in others)
                ServiceOptionTile(
                  name: s.name,
                  details: '${s.minutes} ${t.min}',
                  selected: f.selected.contains(s.id),
                  trailing: Text(
                    fmt.money(s.price),
                    style: AppTextStyles.smallBold,
                  ),
                  onTap: () => flow.toggleService(s.id),
                ),
            ],
          ),
        if (store.resourceError(SalonResource.services) != null)
          ResourceError(SalonResource.services, hasData: services.isNotEmpty)
        else if (services.isEmpty)
          MutedMessageCard(t.noServices),
        if (f.selectedFromPackage.isNotEmpty)
          NoteBox.text(
            t.pkgBookingNote,
            tone: NoteTone.info,
            icon: AppIcons.info,
          ),
        if (f.error != null) NoteBox.text(f.error!),
      ],
    );
  }
}
