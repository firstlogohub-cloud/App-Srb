import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/link_button.dart';
import '../../../common/widgets/note_box.dart';
import '../../../common/widgets/package_usage_list.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../bookings/widgets/booking_details_sheet.dart';
import '../models/package_view.dart';
import 'package_next_booking_row.dart';

class MyPackageCard extends StatelessWidget {
  const MyPackageCard({
    super.key,
    required this.package,
    required this.onDetails,
    required this.onBook,
  });

  final PackageView package;
  final VoidCallback onDetails;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = package;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Row(
            spacing: AppDimensions.g8,
            children: [
              Expanded(child: Text(p.name, style: AppTextStyles.title16)),
              StatusBadge(p.badge, tone: p.tone),
            ],
          ),
          if (p.isPending) NoteBox.text(p.pendingText),
          if (p.items.isNotEmpty)
            PackageUsageList(items: p.items, showBars: p.isActive),
          if ((p.nextBookingRef, p.nextBookingLine) case (
            final ref?,
            final line?,
          ))
            PackageNextBookingRow(
              line: line,
              onOpen: () => showBookingDetailsSheet(context, ref),
            ),
          Row(
            spacing: AppDimensions.g8,
            children: [
              Expanded(
                child: Text(p.statusLine, style: AppTextStyles.smallMuted),
              ),
              LinkButton(label: t.details, onPressed: onDetails),
            ],
          ),
          if (p.isActive)
            AppButton.secondary(label: t.bookFromPkg, onPressed: onBook),
        ],
      ),
    );
  }
}
