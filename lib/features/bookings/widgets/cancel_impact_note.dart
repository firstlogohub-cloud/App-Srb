import 'package:flutter/material.dart';

import '../../../common/widgets/note_box.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/data/models/booking.dart';
import '../../../core/state/app_scope.dart';
import '../data/booking_models.dart';

class CancelImpactNote extends StatelessWidget {
  const CancelImpactNote({
    super.key,
    required this.booking,
    required this.preview,
  });

  final Booking? booking;
  final CancelPreviewDto preview;

  String _text(BuildContext context) {
    final t = context.t;
    final fmt = context.fmt;
    final package = booking?.items.where((i) => i.fromPackage).toList();
    if (package == null || package.isEmpty) {
      return preview.freeCancel ? t.cxPaid : t.cxLateNow;
    }
    final visits = fmt.visits(package.length);
    final name =
        context.store.subscription(package.first.subscriptionId!)?.name ??
        booking?.package?.name ??
        '';
    return preview.freeCancel
        ? t.cxFree(v: visits, p: name)
        : t.cxLate(h: fmt.hours(preview.cancelFreeHours), v: visits, p: name);
  }

  @override
  Widget build(BuildContext context) {
    return NoteBox.text(
      _text(context),
      tone: preview.freeCancel ? NoteTone.ok : NoteTone.warn,
      icon: AppIcons.info,
    );
  }
}
