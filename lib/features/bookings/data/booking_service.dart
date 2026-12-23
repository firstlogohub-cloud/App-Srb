import 'package:dio/dio.dart' show ListFormat, ListParam;

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import 'booking_models.dart';

enum BookingScope { upcoming, past, all }

class BookingService {
  const BookingService(this._client);

  final ApiClient _client;

  Future<QuoteDto> quote(int linkId, List<int> serviceIds) async =>
      QuoteDto.fromJson(
        JsonReader.of(
          await _client.get(
            ApiEndpoints.quote(linkId),
            query: {'service_ids': ListParam(serviceIds, ListFormat.csv)},
          ),
        ),
      );

  Future<AvailabilityDto> availability(
    int linkId,
    AvailabilityQuery query,
  ) async => AvailabilityDto.fromJson(
    JsonReader.of(
      await _client.get(
        ApiEndpoints.availability(linkId),
        query: query.toQuery(),
      ),
    ),
  );

  Future<BookingDto> create(
    int linkId,
    CreateBookingRequest request, {
    required String idempotencyKey,
  }) async => _booking(
    await _client.post(
      ApiEndpoints.branchBookings(linkId),
      body: request.toJson(),
      headers: {'Idempotency-Key': idempotencyKey},
    ),
  );

  Future<ResultsResponse<BookingDto>> list(BookingScope scope) async =>
      ResultsResponse.fromJson(
        await _client.get(ApiEndpoints.bookings, query: {'scope': scope.name}),
        BookingDto.fromJson,
      );

  Future<BookingDto> details(String ref) async =>
      _booking(await _client.get(ApiEndpoints.booking(ref)));

  Future<CancelPreviewDto> cancelPreview(String ref) async =>
      CancelPreviewDto.fromJson(
        JsonReader.of(await _client.get(ApiEndpoints.cancelPreview(ref))),
      );

  Future<BookingDto> cancel(String ref) async =>
      _booking(await _client.post(ApiEndpoints.cancelBooking(ref)));

  Future<BookingDto> reschedule(String ref, RescheduleRequest request) async =>
      _booking(
        await _client.post(
          ApiEndpoints.rescheduleBooking(ref),
          body: request.toJson(),
        ),
      );

  BookingDto _booking(Object? json) => BookingDto.fromJson(JsonReader.of(json));
}
