import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import 'loyalty_models.dart';

class LoyaltyService {
  const LoyaltyService(this._client);

  static const pageSize = 20;

  final ApiClient _client;

  Future<List<LoyaltyAccount>> accounts() async => ResultsResponse.fromJson(
    await _client.get(ApiEndpoints.loyalty),
    LoyaltyAccount.fromJson,
  ).results;

  Future<LoyaltyAccount?> details(int linkId) async =>
      LoyaltyAccount.fromDetails(
        JsonReader.of(await _client.get(ApiEndpoints.branchLoyalty(linkId))),
      );

  Future<LoyaltyHistoryPage> history(int linkId, {int offset = 0}) async =>
      LoyaltyHistoryPage.fromJson(
        await _client.get(
          ApiEndpoints.loyaltyHistory(linkId),
          query: {'limit': pageSize, 'offset': offset},
        ),
      );
}
