import 'package:flutter/material.dart';

import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_sheet.dart';
import '../../../common/widgets/key_value_list.dart';
import '../../../common/widgets/note_box.dart';
import '../../../common/widgets/package_usage_list.dart';
import '../../../common/widgets/status_badge.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../routing/app_navigator.dart';
import '../models/package_view.dart';

void showPackageDetailsSheet(BuildContext context, String subscriptionId) =>
    showAppSheet<void>(
      context,
      (_) => PackageDetailsSheet(subscriptionId: subscriptionId),
    );

class PackageDetailsSheet extends StatelessWidget {
  const PackageDetailsSheet({super.key, required this.subscriptionId});

  final String subscriptionId;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final sub = context.store.subscription(subscriptionId);
    if (sub == null) return const SizedBox.shrink();
    final p = PackageView.of(sub, t, context.fmt);
    final nav = Navigator.of(context);

    void closeThen(void Function(BuildContext ctx) action) {
      final root = nav.context;
      nav.pop();
      action(root);
    }

    return AppSheet(
      children: [
        Row(
          spacing: AppDimensions.g8,
          children: [
            Expanded(child: Text(p.name, style: AppTextStyles.h2)),
            StatusBadge(p.badge, tone: p.tone),
          ],
        ),
        Text(p.summary, style: AppTextStyles.smallMuted),
        if (p.items.isNotEmpty)
          PackageUsageList(items: p.items, showBars: p.isActive),
        DividedColumn(
          children: [
            KeyValueRow(label: t.paid, value: p.price),
            KeyValueRow(label: t.status, value: p.statusLine),
            if (p.nextBookingLine case final line?)
              KeyValueRow(label: t.pkgNext, value: line),
          ],
        ),
        if (p.isPending)
          Column(
            spacing: AppDimensions.g8,
            children: [
              NoteBox.text(p.pendingText),
              AppButton.ghost(
                label: t.cancelReq,
                foreground: AppColors.danger,
                onPressed: () => closeThen((ctx) async {
                  final t = ctx.readT;
                  try {
                    await ctx.readStore.cancelPackageRequest(p.id);
                    if (ctx.mounted) ctx.showToast(t.reqCancelled);
                  } on ApiException catch (e) {
                    if (ctx.mounted) ctx.showToast(apiErrorText(t, e));
                  }
                }),
              ),
            ],
          ),
        if (p.isActive)
          AppButton(
            label: t.bookFromPkg,
            onPressed: () => closeThen(
              (ctx) => AppNavigator.openBooking(
                ctx,
                preselectedServiceId: p.firstAvailableServiceId,
              ),
            ),
          ),
      ],
    );
  }
}
