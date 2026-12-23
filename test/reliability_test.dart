import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:srb_customer_app/core/config/app_config.dart';
import 'package:srb_customer_app/core/data/app_services.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/data/booking_attempts.dart';
import 'package:srb_customer_app/core/data/models/booking.dart';
import 'package:srb_customer_app/core/network/api_exception.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';
import 'package:srb_customer_app/features/bookings/data/booking_models.dart';

import 'support/fake_api.dart';

class BrokenStorage extends MemoryStorage {
  bool broken = false;

  @override
  Future<void> write(String key, String value) async {
    if (broken) throw PlatformException(code: 'broken');
    await super.write(key, value);
  }

  @override
  Future<String?> readOrThrow(String key) async {
    if (broken) throw PlatformException(code: 'broken');
    return super.readOrThrow(key);
  }
}

void main() {
  const create = 'POST branches/6/bookings';
  const move = 'POST bookings/6-1/reschedule';
  const cancel = 'POST bookings/6-1/cancel';
  late FakeApi api;
  late BrokenStorage storage;

  setUp(() {
    api = FakeApi();
    storage = BrokenStorage();
  });

  Future<AppStore> start() async {
    final store = AppStore(fakeServices(api, storage));
    if (storage.values[StorageKeys.accessToken] == null) {
      await store.sendOtp('0500000001');
      await store.verifyOtp('123456');
    } else {
      await store.restoreSession();
    }
    await store.refreshAccount();
    return store;
  }

  DateTime at(int hour) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + 2, hour);
  }

  CreateBookingRequest want(int hour) =>
      CreateBookingRequest(serviceIds: const [34], start: at(hour));

  Never lose(RequestOptions r) => throw DioException.receiveTimeout(
    timeout: const Duration(seconds: 1),
    requestOptions: r,
  );

  Map<String, dynamic> stored(int hour) =>
      FakeApi.booking('6-90', start: '$hour:00');

  void age() {
    for (final key in storage.values.keys.toList()) {
      if (!key.contains('attempt')) continue;
      storage.values[key] = storage.values[key]!.replaceFirstMapped(
        RegExp('"sent_at":"[^"]+"'),
        (_) => '"sent_at":"2020-01-01T00:00:00"',
      );
    }
  }

  Iterable<String> attempts() =>
      storage.values.keys.where((k) => k.contains('attempt'));

  group('environment', () {
    AppConfig resolve(String env, String url, {bool release = false}) =>
        AppConfig.resolve(environment: env, baseUrl: url, release: release);
    const live = AppConfig.productionUrl;
    const dev = 'https://dev.test/api';

    test('a development build has no default server', () {
      expect(resolve('', '').baseUrl, isNull);
      expect(resolve('', dev).baseUrl, isNull);
      expect(resolve('development', '').baseUrl, isNull);
      expect(resolve('staging', '').baseUrl, isNull);
      expect(resolve('prod', dev).baseUrl, isNull);
      expect(resolve('development', 'http://dev.test').baseUrl, isNull);
    });

    test('development and staging never reach production', () {
      for (final env in ['development', 'staging']) {
        expect(resolve(env, dev).baseUrl, '$dev/');
        for (final url in [
          live,
          'https://APP.SRBAPP.COM/api',
          'https://app.srbapp.com./api',
          'https://app.srbapp.com:443/other',
          'https://user@app.srbapp.com/api',
        ]) {
          expect(resolve(env, url).baseUrl, isNull, reason: url);
        }
      }
    });

    test('a release build uses production only', () {
      expect(resolve('', '', release: true).baseUrl, live);
      expect(resolve('production', live, release: true).baseUrl, live);
      expect(resolve('production', dev, release: true).baseUrl, isNull);
      expect(resolve('', dev, release: true).baseUrl, isNull);
      expect(resolve('development', dev, release: true).baseUrl, isNull);
      expect(resolve('staging', dev, release: true).baseUrl, isNull);
    });

    test('an unset server sends nothing, even with saved tokens', () async {
      storage.values[StorageKeys.accessToken] = 'live';
      storage.values[StorageKeys.refreshToken] = 'live';
      final services = AppServices.create(
        config: resolve('', ''),
        storage: storage,
        languageCode: () => 'en',
        adapter: api,
      );
      expect(await services.session.restore(), isFalse);
      final store = AppStore(services);
      await expectLater(
        store.sendOtp('0500000001'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiFailureKind.notConfigured,
          ),
        ),
      );
      expect(api.requests, isEmpty);
    });

    test('each environment keeps its own session', () async {
      await start();
      final services = AppServices.create(
        config: resolve('development', dev),
        storage: storage,
        languageCode: () => 'en',
        adapter: api,
      );
      expect(await services.session.restore(), isFalse);
      expect(storage.values[StorageKeys.accessToken], 'access-1');
    });
  });

  group('create', () {
    test('two submissions at once send one request', () async {
      final store = await start();
      final first = store.createBooking(6, want(12));
      await expectLater(
        store.createBooking(6, want(12)),
        throwsA(isA<RequestStillRunning>()),
      );
      await first;
      expect(api.calls(create), hasLength(1));
      await store.createBooking(6, want(13));
      expect(api.calls(create), hasLength(2));
    });

    test('nothing is sent when the attempt cannot be saved', () async {
      final store = await start();
      storage.broken = true;
      await expectLater(
        store.createBooking(6, want(12)),
        throwsA(isA<AttemptNotSaved>()),
      );
      expect(api.calls(create), isEmpty);
      storage.broken = false;
      await store.createBooking(6, want(12));
      expect(api.calls(create), hasLength(1));
    });

    test('a stored booking is found without sending again', () async {
      api.overrides[create] = (r) {
        api.bookings.add(stored(12));
        lose(r);
      };
      final store = await start();
      await expectLater(
        store.createBooking(6, want(12)),
        throwsA(isA<ApiException>()),
      );
      final booking = await (await start()).createBooking(6, want(12));
      expect(booking.ref, '6-90');
      expect(api.calls(create), hasLength(1));
      expect(attempts(), isEmpty);
    });

    test('a retry after restart reuses the key', () async {
      api.overrides[create] = lose;
      await expectLater(
        (await start()).createBooking(6, want(12)),
        throwsA(isA<ApiException>()),
      );
      api.overrides.remove(create);
      await (await start()).createBooking(6, want(12));
      final keys = api.calls(create).map((r) => r.headers['Idempotency-Key']);
      expect(keys.length, 2);
      expect(keys.toSet(), hasLength(1));
    });

    test('a different booking waits for a late first request', () async {
      api.overrides[create] = lose;
      final store = await start();
      await expectLater(
        store.createBooking(6, want(12)),
        throwsA(isA<ApiException>()),
      );
      await expectLater(
        store.createBooking(6, want(15)),
        throwsA(isA<RequestStillRunning>()),
      );
      expect(api.calls(create), hasLength(1));
      age();
      api.overrides.remove(create);
      await (await start()).createBooking(6, want(15));
      expect(api.calls(create), hasLength(2));
    });

    test('a failed check never sends', () async {
      api.overrides[create] = lose;
      await expectLater(
        (await start()).createBooking(6, want(12)),
        throwsA(isA<ApiException>()),
      );
      final store = await start();
      api.overrides['GET bookings'] = (_) =>
          FakeResponse.error(500, 'server_error');
      await expectLater(
        store.createBooking(6, want(12)),
        throwsA(isA<ApiException>()),
      );
      expect(api.calls(create), hasLength(1));
      expect(attempts(), hasLength(1));
    });

    test('an error without a documented code keeps protection', () async {
      api.overrides[create] = (_) => const FakeResponse(404, {'x': 1});
      await expectLater(
        (await start()).createBooking(6, want(12)),
        throwsA(isA<ApiException>()),
      );
      expect(attempts(), hasLength(1));
    });

    test('a documented rejection ends the attempt', () async {
      api.overrides[create] = (_) =>
          FakeResponse.error(409, 'slot_unavailable');
      await expectLater(
        (await start()).createBooking(6, want(12)),
        throwsA(isA<ApiException>()),
      );
      expect(attempts(), isEmpty);
    });
  });

  group('reschedule', () {
    RescheduleRequest to(int hour) =>
        RescheduleRequest(start: at(hour), employeeId: 3);

    setUp(() => api.bookings.add(FakeApi.booking('6-1')));

    Future<void> loseBoth(AppStore store, {required bool applied}) async {
      api.overrides[move] = lose;
      api.overrides['GET bookings/6-1'] = (_) =>
          FakeResponse.error(500, 'server_error');
      await expectLater(
        store.rescheduleBooking(store.booking('6-1')!, to(18)),
        throwsA(isA<ApiException>()),
      );
      if (applied) api.bookings.single['start_time'] = '18:00';
      api.overrides.remove('GET bookings/6-1');
      api.overrides.remove(move);
    }

    test('a retry after restart does not move twice', () async {
      await loseBoth(await start(), applied: true);
      final store = await start();
      final booking = await store.rescheduleBooking(
        store.booking('6-1')!,
        to(18),
      );
      expect(booking.at, at(18));
      expect(api.calls(move), hasLength(1));
      expect(attempts(), isEmpty);
    });

    test('a retry waits while the first may still be running', () async {
      await loseBoth(await start(), applied: false);
      var store = await start();
      for (final hour in [18, 20]) {
        await expectLater(
          store.rescheduleBooking(store.booking('6-1')!, to(hour)),
          throwsA(isA<RequestStillRunning>()),
        );
      }
      expect(api.calls(move), hasLength(1));
      age();
      store = await start();
      await store.rescheduleBooking(store.booking('6-1')!, to(18));
      expect(api.calls(move), hasLength(2));
    });

    test('two submissions at once send one request', () async {
      final store = await start();
      final booking = store.booking('6-1')!;
      final first = store.rescheduleBooking(booking, to(18));
      await expectLater(
        store.rescheduleBooking(booking, to(20)),
        throwsA(isA<RequestStillRunning>()),
      );
      await first;
      expect(api.calls(move), hasLength(1));
    });

    test('a closed window stays a failure', () async {
      api.overrides[move] = (_) =>
          FakeResponse.error(409, 'reschedule_window_closed');
      final store = await start();
      await expectLater(
        store.rescheduleBooking(store.booking('6-1')!, to(18)),
        throwsA(isA<ApiException>()),
      );
      expect(attempts(), isEmpty);
    });
  });

  group('cancel', () {
    setUp(() => api.bookings.add(FakeApi.booking('6-1')));

    test('a second try reports what the server already did', () async {
      final store = await start();
      api.bookings.single['status'] = 'cancelled';
      api.overrides[cancel] = (_) =>
          FakeResponse.error(409, 'cancel_not_allowed');
      final result = await store.cancelBooking('6-1');
      expect(result.status, BookingStatus.cancelled);
    });

    test('a refusal is never shown as cancelled', () async {
      final store = await start();
      api.overrides[cancel] = (_) =>
          FakeResponse.error(409, 'cancel_not_allowed');
      await expectLater(
        store.cancelBooking('6-1'),
        throwsA(isA<ApiException>()),
      );
      expect(store.booking('6-1')!.isUpcoming, isTrue);
    });

    test('cancel and move cannot run together', () async {
      final store = await start();
      final first = store.cancelBooking('6-1');
      await expectLater(
        store.rescheduleBooking(
          store.booking('6-1')!,
          RescheduleRequest(start: at(18)),
        ),
        throwsA(isA<RequestStillRunning>()),
      );
      await first;
      expect(api.calls(move), isEmpty);
    });
  });
}
