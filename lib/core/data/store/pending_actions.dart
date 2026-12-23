import 'store_core.dart';

mixin PendingActions on StoreCore {
  Future<int> redeemInvitation(String code) => pending.redeemInvitation(code);

  Future<String> scanInvitation() => pending.scanInvitation();
}
