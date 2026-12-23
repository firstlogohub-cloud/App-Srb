import 'package:flutter/material.dart';

import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/link_button.dart';
import '../../../common/widgets/note_box.dart';
import '../../../common/widgets/package_usage_list.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/data/models/subscription.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../packages/models/package_view.dart';

class ActivePackageCard extends StatelessWidget {
  const ActivePackageCard({
    super.key,
    required this.subscription,
    required this.onDetails,
  });

  final Subscription subscription;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final view = PackageView.of(subscription, t, fmt);
    final daysLeft = subscription.daysLeft;
    final expLine = daysLeft == null
        ? view.statusLine
        : '${view.statusLine} · ${t.inDays(d: fmt.days(daysLeft))}';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Row(
            spacing: AppDimensions.g8,
            children: [
              Expanded(child: Text(t.activePkg, style: AppTextStyles.label)),
              StatusBadge(t.stActive),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppDimensions.g12,
            children: [
              Text('${subscription.left}', style: AppTextStyles.packageLeft),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(view.name, style: AppTextStyles.bodyBold),
                      Text(t.remaining, style: AppTextStyles.smallMuted),
                    ],
                  ),
                ),
              ),
            ],
          ),
          PackageUsageList(items: view.items),
          if (daysLeft != null && daysLeft <= 7)
            NoteBox.text(
              t.expSoon(d: fmt.days(daysLeft)),
              icon: AppIcons.alert,
            ),
          Row(
            spacing: AppDimensions.g8,
            children: [
              Expanded(child: Text(expLine, style: AppTextStyles.smallMuted)),
              LinkButton(label: t.details, onPressed: onDetails),
            ],
          ),
        ],
      ),
    );
  }
}
