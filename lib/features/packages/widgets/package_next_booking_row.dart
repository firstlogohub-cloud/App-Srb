import 'package:flutter/material.dart';

import '../../../common/widgets/note_box.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_text_styles.dart';

class PackageNextBookingRow extends StatelessWidget {
  const PackageNextBookingRow({
    super.key,
    required this.line,
    required this.onOpen,
  });

  final String line;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return NoteBox(
      tone: NoteTone.info,
      icon: AppIcons.calendar,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.pkgNext, style: AppTextStyles.smallMuted),
          Text(line, style: AppTextStyles.bodyBold),
        ],
      ),
    );
  }
}
