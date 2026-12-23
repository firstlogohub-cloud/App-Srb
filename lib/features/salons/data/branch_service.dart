import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import 'branch_models.dart';

class BranchService {
  const BranchService(this._client);

  final ApiClient _client;

  Future<List<BranchDto>> branches() async => ResultsResponse.fromJson(
    await _client.get(ApiEndpoints.branches),
    BranchDto.fromJson,
  ).results;

  Future<BranchDetailsDto> details(int linkId) async =>
      BranchDetailsDto.fromJson(
        JsonReader.of(await _client.get(ApiEndpoints.branch(linkId))),
      );

  Future<ResultsResponse<ServiceDto>> services(int linkId) async =>
      ResultsResponse.fromJson(
        await _client.get(ApiEndpoints.services(linkId)),
        ServiceDto.fromJson,
      );

  Future<ResultsResponse<EmployeeDto>> employees(int linkId) async =>
      ResultsResponse.fromJson(
        await _client.get(ApiEndpoints.employees(linkId)),
        EmployeeDto.fromJson,
      );
}
