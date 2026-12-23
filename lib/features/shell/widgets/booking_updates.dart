import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/data/app_store.dart';
import '../../../core/state/app_scope.dart';

class BookingUpdates extends StatefulWidget {
  const BookingUpdates({super.key, required this.tab, required this.child});

  static const interval = Duration(seconds: 20);

  final AppTab tab;
  final Widget child;

  @override
  State<BookingUpdates> createState() => _BookingUpdatesState();
}

class _BookingUpdatesState extends State<BookingUpdates> {
  late final Timer _timer;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(BookingUpdates.interval, (_) {
      if (_inForeground && context.readStore.awaitsConfirmation) {
        unawaited(_refresh());
      }
    });
  }

  @override
  void didUpdateWidget(BookingUpdates old) {
    super.didUpdateWidget(old);
    if (widget.tab == old.tab) return;
    if (widget.tab == AppTab.account) {
      unawaited(context.readStore.reloadProfile());
    } else {
      unawaited(_refresh());
    }
  }

  bool get _inForeground => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed => true,
    _ => false,
  };

  Future<void> _refresh() async {
    final store = context.readStore;
    if (_refreshing || store.loading || store.salonId == null) return;
    _refreshing = true;
    try {
      await store.refreshAccount();
    } finally {
      _refreshing = false;
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
