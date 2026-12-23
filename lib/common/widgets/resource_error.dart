import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/data/app_store.dart';
import '../../core/state/app_scope.dart';
import 'load_error_card.dart';
import 'note_box.dart';

class ResourceError extends StatelessWidget {
  const ResourceError(this.resource, {super.key, required this.hasData});

  final SalonResource resource;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final error = store.resourceError(resource);
    if (error == null) return const SizedBox.shrink();
    if (hasData) return NoteBox.text(context.t.someDataMissing);
    return LoadErrorCard(
      error: error,
      onRetry: () => unawaited(store.refresh()),
    );
  }
}
