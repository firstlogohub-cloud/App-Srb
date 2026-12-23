import '../network/api_exception.dart';

enum PendingFeature { redeemInvitation, scanInvitation }

class PendingFeatureException extends ApiException {
  const PendingFeatureException(this.feature) : super(ApiFailureKind.unknown);

  final PendingFeature feature;
}

abstract interface class PendingBackend {
  Future<int> redeemInvitation(String code);
  Future<String> scanInvitation();
}

class AwaitingBackend implements PendingBackend {
  const AwaitingBackend();

  Future<T> _pending<T>(PendingFeature feature) =>
      Future.error(PendingFeatureException(feature));

  @override
  Future<int> redeemInvitation(String code) =>
      _pending(PendingFeature.redeemInvitation);

  @override
  Future<String> scanInvitation() => _pending(PendingFeature.scanInvitation);
}
