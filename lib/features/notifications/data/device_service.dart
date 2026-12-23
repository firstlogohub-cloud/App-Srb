import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class DeviceRegistration {
  const DeviceRegistration({
    required this.fcmToken,
    required this.platform,
    required this.appVersion,
  });

  final String fcmToken;
  final String platform;
  final String appVersion;

  Map<String, dynamic> toJson() => {
    'fcm_token': fcmToken,
    'platform': platform,
    'app_version': appVersion,
  };
}

class DeviceService {
  const DeviceService(this._client);

  final ApiClient _client;

  Future<void> register(DeviceRegistration registration) =>
      _client.post(ApiEndpoints.devices, body: registration.toJson());
}
