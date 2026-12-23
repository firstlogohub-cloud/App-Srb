import 'package:flutter_test/flutter_test.dart';
import 'package:srb_customer_app/core/data/models/booking.dart';
import 'package:srb_customer_app/core/data/models/subscription.dart';
import 'package:srb_customer_app/core/network/api_exception.dart';
import 'package:srb_customer_app/core/network/api_response.dart';
import 'package:srb_customer_app/core/utils/formatters.dart';
import 'package:srb_customer_app/core/utils/idempotency_key.dart';
import 'package:srb_customer_app/features/bookings/data/booking_models.dart';
import 'package:srb_customer_app/features/bookings/data/booking_service.dart';
import 'package:srb_customer_app/features/packages/data/package_models.dart';
import 'package:srb_customer_app/features/packages/data/package_service.dart';
import 'package:srb_customer_app/core/storage/session_manager.dart';

import 'support/fake_api.dart';

void main() {
  test('parses a booking', () {
    final dto = BookingDto.fromJson(JsonReader(FakeApi.booking('6-42')));
    expect(dto.linkId, 6);
    expect(dto.totalPrice, 21.74);
    expect((dto.start.hour, dto.start.minute), (12, 30));
    expect(dto.toBooking().status, BookingStatus.pending);
  });

  test('tolerates missing optional booking fields', () {
    final json = FakeApi.booking('6-42')
      ..['employee'] = null
      ..remove('from_app')
      ..remove('reschedule_count')
      ..remove('late_cancel')
      ..['status'] = 'no_show';
    final booking = BookingDto.fromJson(JsonReader(json)).toBooking();
    expect(booking.staffId, isNull);
    expect(booking.status, BookingStatus.unknown);
  });

  test('rejects a booking without its reference', () {
    final json = FakeApi.booking('6-42')..remove('ref');
    expect(
      () => BookingDto.fromJson(JsonReader(json)),
      throwsA(isA<ApiException>()),
    );
  });

  test('serializes booking requests', () {
    final start = DateTime(2026, 12, 5, 9, 5);
    expect(CreateBookingRequest(serviceIds: [34], start: start).toJson(), {
      'service_ids': [34],
      'date': '2026-12-05',
      'start': '09:05',
    });
    expect(
      RescheduleRequest(start: start, employeeId: 3).toJson()['employee_id'],
      3,
    );
    final query = AvailabilityQuery(
      date: start,
      serviceIds: [34, 33],
    ).toQuery();
    expect((query['date'], query['step']), ('2026-12-05', 15));
  });

  test('parses packages with and without expiry', () async {
    final services = fakeServices(FakeApi());
    await services.session.save(
      const AuthTokens(access: 'access-1', refresh: 'refresh-1'),
    );
    final owned = await services.packages.owned(OwnedPackageFilter.all);
    final package = owned.results.single.toSubscription();
    expect((package.left, package.total), (7, 10));
    expect(package.expiresAt, isNull);
    expect(package.daysLeft, isNull);
    expect(package.state, SubscriptionState.active);
    final plan = (await services.packages.offers(6)).results.single.toPlan();
    expect(plan.neverExpires, isTrue);
    expect((plan.price, plan.saving), (150, 50));
  });

  test('parses booking details and quotes', () async {
    final api = FakeApi()..bookings.add(FakeApi.booking('6-42'));
    final services = fakeServices(api);
    await services.session.save(
      const AuthTokens(access: 'access-1', refresh: 'refresh-1'),
    );
    expect((await services.bookings.details('6-42')).ref, '6-42');
    expect((await services.bookings.list(BookingScope.all)).results.length, 1);
    expect((await services.bookings.quote(6, [34, 33])).totalPrice, 21.74);
    expect(api.requests.last.uri.query, startsWith('service_ids=34,33&_='));
  });

  test('maps package states', () {
    expect(OwnedPackageDto.parseStatus('finished'), SubscriptionState.done);
    expect(OwnedPackageDto.parseStatus('expired'), SubscriptionState.expired);
  });

  test('formats money and phones', () {
    const fmt = AppFormatters(false);
    expect(fmt.money(21.74), 'SAR 21.74');
    expect(fmt.money(150.0), 'SAR 150');
    expect(AppFormatters.phone('966500000001'), '+966 50 000 0001');
    expect(AppFormatters.phone(''), '');
    expect(fmt.hours(1), '1 hour');
    const ar = AppFormatters(true);
    expect(ar.hours(3), '3 ساعات');
    expect(ar.hours(24), '24 ساعة');
  });

  test('idempotency keys are unique UUIDs', () {
    final keys = {for (var i = 0; i < 200; i++) newIdempotencyKey()};
    expect(keys.length, 200);
    expect(
      keys.first,
      matches(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'),
    );
  });
}
