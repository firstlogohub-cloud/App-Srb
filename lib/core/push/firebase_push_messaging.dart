import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'push_messaging.dart';

class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging._();

  static Future<PushMessaging> start() async {
    try {
      await Firebase.initializeApp();
      return FirebasePushMessaging._();
    } on Object {
      return const NoPushMessaging();
    }
  }

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  bool get isAvailable => true;

  @override
  String get platform => Platform.isIOS ? 'ios' : 'android';

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> token() async {
    if (Platform.isIOS && await _messaging.getAPNSToken() == null) {
      await Future<void>.delayed(const Duration(seconds: 2));
      if (await _messaging.getAPNSToken() == null) return null;
    }
    return _messaging.getToken();
  }

  @override
  Stream<String> get tokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<void> get received => FirebaseMessaging.onMessage;

  @override
  Stream<void> get opened => FirebaseMessaging.onMessageOpenedApp;

  @override
  Future<bool> launchedFromNotification() async =>
      await _messaging.getInitialMessage() != null;
}
