import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../bookings/data/booking_models.dart';
import 'rating_models.dart';

class RatingService {
  const RatingService(this._client);

  final ApiClient _client;

  Future<RatingOptions> options() async => RatingOptions.fromJson(
    JsonReader.of(await _client.get(ApiEndpoints.ratingOptions)),
  );

  Future<List<BookingDto>> pending() async => ResultsResponse.fromJson(
    await _client.get(ApiEndpoints.pendingRatings),
    BookingDto.fromJson,
  ).results;

  Future<RatingReceipt> submit(String ref, RatingRequest request) async =>
      RatingReceipt.fromJson(
        JsonReader.of(
          await _client.post(
            ApiEndpoints.rateBooking(ref),
            body: request.toJson(),
          ),
        ),
      );
}
