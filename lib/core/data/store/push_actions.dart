import 'dart:async';

import '../../../features/notifications/data/device_service.dart';
import '../../network/api_exception.dart';
import 'notification_actions.dart';
import 'store_core.dart';

mixin PushActions on StoreCore, NotificationActions {
  void Function()? onNotificationOpened;
  bool _listening = false;
  String? _registeredToken;

  Future<void> startPush() async {
    final push = services.push;
    if (!push.isAvailable) return;
    try {
      if (!await push.requestPermission()) return;
      _listen();
      final token = await push.token();
      if (token != null) await _register(token);
      if (await push.launchedFromNotification()) onNotificationOpened?.call();
    } on Object {
      return;
    }
  }

  void _listen() {
    if (_listening) return;
    _listening = true;
    final push = services.push;
    push.tokenRefresh.listen((token) => unawaited(_register(token)));
    push.received.listen((_) => unawaited(loadNotificationCount()));
    push.opened.listen((_) {
      unawaited(loadNotificationCount());
      onNotificationOpened?.call();
    });
  }

  Future<void> _register(String token) async {
    if (customer == null) return;
    final key = '${customer!.id}:$token';
    if (key == _registeredToken) return;
    try {
      await run(
        () => services.devices.register(
          DeviceRegistration(
            fcmToken: token,
            platform: services.push.platform,
            appVersion: services.appVersion,
          ),
        ),
      );
      _registeredToken = key;
    } on ApiException {
      return;
    }
  }
}
