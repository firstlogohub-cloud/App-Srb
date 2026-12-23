abstract interface class PushMessaging {
  bool get isAvailable;
  String get platform;
  Future<bool> requestPermission();
  Future<String?> token();
  Stream<String> get tokenRefresh;
  Stream<void> get received;
  Stream<void> get opened;
  Future<bool> launchedFromNotification();
}

class NoPushMessaging implements PushMessaging {
  const NoPushMessaging();

  @override
  bool get isAvailable => false;

  @override
  String get platform => '';

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Stream<void> get received => const Stream.empty();

  @override
  Stream<void> get opened => const Stream.empty();

  @override
  Future<bool> launchedFromNotification() async => false;
}
