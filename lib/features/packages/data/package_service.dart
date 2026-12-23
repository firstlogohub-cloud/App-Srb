import '../../../core/data/models/package_request.dart';
import '../../../core/data/models/subscription.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import 'package_models.dart';
import 'package_request_models.dart';

enum OwnedPackageFilter { active, finished, expired, cancelled, all }

class PackageService {
  const PackageService(this._client);

  final ApiClient _client;

  Future<ResultsResponse<PackageOfferDto>> offers(int linkId) async =>
      ResultsResponse.fromJson(
        await _client.get(ApiEndpoints.branchPackages(linkId)),
        PackageOfferDto.fromJson,
      );

  Future<ResultsResponse<OwnedPackageDto>> owned(
    OwnedPackageFilter filter,
  ) async => ResultsResponse.fromJson(
    await _client.get(ApiEndpoints.myPackages, query: {'status': filter.name}),
    OwnedPackageDto.fromJson,
  );

  Future<ResultsResponse<PackageRequest>> requests() async =>
      ResultsResponse.fromJson(
        await _client.get(ApiEndpoints.packageRequests),
        PackageRequestDto.fromJson,
      );

  Future<PackageRequest> request(
    int linkId,
    int packageId,
    PaymentMethod method,
  ) async => _request(
    await _client.post(
      ApiEndpoints.requestPackage(linkId, packageId),
      body: PackageRequestDto.body(method),
    ),
  );

  Future<PackageRequest> cancelRequest(int id) async =>
      _request(await _client.post(ApiEndpoints.cancelPackageRequest(id)));

  PackageRequest _request(Object? json) =>
      PackageRequestDto.fromJson(JsonReader.of(json));
}
