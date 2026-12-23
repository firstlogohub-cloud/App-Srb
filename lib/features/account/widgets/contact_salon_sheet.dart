import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/app_sheet.dart';
import '../../../common/widgets/key_value_list.dart';
import '../../../common/widgets/list_row.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/utils/external_link.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../salons/models/opening_hours_text.dart';

void showContactSalonSheet(BuildContext context) {
  if (context.readStore.catalog?.contact == null) {
    unawaited(context.readStore.refresh());
    return context.showToast(context.readT.loadErrT);
  }
  showAppSheet<void>(context, (_) => const ContactSalonSheet());
}

class ContactSalonSheet extends StatelessWidget {
  const ContactSalonSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final salon = context.store.salon;
    final contact = context.store.catalog?.contact;
    final week = context.store.catalog?.workingHours ?? const [];
    final hours = openingHoursText(week, t, context.fmt);
    final nav = Navigator.of(context);

    Future<void> open(String link, String value) async {
      final root = nav.context;
      nav.pop();
      if (await openExternalLink(link)) return;
      await Clipboard.setData(ClipboardData(text: value));
      if (root.mounted) root.showToast(root.readT.copied);
    }

    Widget row(String icon, String title, String value, String link) => ListRow(
      onTap: () => open(link, value),
      chevron: true,
      chevronColor: AppColors.textMuted,
      leading: Container(
        width: AppDimensions.contactIcon,
        height: AppDimensions.contactIcon,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: AppRadius.all(AppRadius.r14),
        ),
        child: AppIcon(icon, color: AppColors.brand),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodyBold),
          Text(
            value,
            textDirection: icon == AppIcons.pin ? null : TextDirection.ltr,
            style: AppTextStyles.xsMuted,
          ),
        ],
      ),
    );

    return AppSheet(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(salon?.name ?? '', style: AppTextStyles.h2),
            Text(
              '${salon?.area ?? ''} · ${week.isEmpty ? '${t.hours}: ' : ''}$hours',
              style: AppTextStyles.smallMuted,
            ),
          ],
        ),
        if (contact != null)
          DividedColumn(
            children: [
              if (contact.phone.isNotEmpty)
                row(
                  AppIcons.phone,
                  t.call,
                  AppFormatters.phone(contact.phone),
                  contact.phoneUrl,
                ),
              if (contact.whatsapp.isNotEmpty)
                row(
                  AppIcons.chat,
                  t.whatsapp,
                  AppFormatters.phone(contact.whatsapp),
                  contact.whatsappUrl,
                ),
              if (contact.mapUrl.isNotEmpty || contact.address.isNotEmpty)
                row(
                  AppIcons.pin,
                  t.directions,
                  contact.address.isNotEmpty
                      ? contact.address
                      : salon?.area ?? '',
                  contact.mapUrl,
                ),
            ],
          ),
      ],
    );
  }
}
