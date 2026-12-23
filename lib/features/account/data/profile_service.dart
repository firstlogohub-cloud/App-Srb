import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import 'profile_models.dart';

class ProfileService {
  const ProfileService(this._client);

  final ApiClient _client;

  Future<ProfileDto> me() async =>
      ProfileDto.fromJson(JsonReader.of(await _client.get(ApiEndpoints.me)));

  Future<void> requestPhoneChange(PhoneChangeRequest request) =>
      _client.post(ApiEndpoints.phoneRequest, body: request.toJson());

  Future<ProfileDto> verifyPhoneChange(PhoneChangeRequest request) async =>
      ProfileDto.fromJson(
        JsonReader.of(
          await _client.post(ApiEndpoints.phoneVerify, body: request.toJson()),
        ),
      );

  Future<ProfileDto> update(ProfileUpdate update) async => ProfileDto.fromJson(
    JsonReader.of(await _client.patch(ApiEndpoints.me, body: update.toJson())),
  );
}
