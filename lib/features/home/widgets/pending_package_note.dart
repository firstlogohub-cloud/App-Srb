import 'package:flutter/material.dart';

import '../../../common/widgets/note_box.dart';
import '../../../core/constants/app_assets.dart';

class PendingPackageNote extends StatelessWidget {
  const PendingPackageNote({
    super.key,
    required this.title,
    required this.text,
    required this.onTap,
  });

  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NoteBox(
      icon: AppIcons.clock,
      onTap: onTap,
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 15),
          children: [
            TextSpan(
              text: '$title\n',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );
  }
}
