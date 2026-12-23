import 'package:flutter/material.dart';

import '../../../common/widgets/app_card.dart';
import '../../../common/widgets/app_toggle.dart';
import '../../../common/widgets/segmented_tabs.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';

class PreferencesCard extends StatelessWidget {
  const PreferencesCard({super.key});

  Future<void> _toggle(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final t = context.readT;
    try {
      await action();
    } on ApiException catch (e) {
      if (context.mounted) context.showToast(apiErrorText(t, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final settings = context.settings;
    final customer = context.store.customer;
    final reminders = customer?.whatsappReminders ?? true;
    final notifications = customer?.notificationsEnabled ?? true;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.g12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppDimensions.g8,
            children: [
              Text(t.lang, style: AppTextStyles.label),
              SegmentedTabs(
                labels: const ['العربية', 'English'],
                selected: settings.isArabic ? 0 : 1,
                onChanged: (i) => settings.setArabic(i == 0),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              spacing: AppDimensions.g12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.waRem, style: AppTextStyles.smallBold),
                      Text(t.waRemD, style: AppTextStyles.xsMuted),
                    ],
                  ),
                ),
                AppToggle(
                  value: reminders,
                  label: t.waRem,
                  onChanged: () => _toggle(
                    context,
                    () => context.readStore.setReminders(!reminders),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              spacing: AppDimensions.g12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.appNotif, style: AppTextStyles.smallBold),
                      Text(t.appNotifD, style: AppTextStyles.xsMuted),
                    ],
                  ),
                ),
                AppToggle(
                  value: notifications,
                  label: t.appNotif,
                  onChanged: () => _toggle(
                    context,
                    () => context.readStore.setNotifications(!notifications),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
