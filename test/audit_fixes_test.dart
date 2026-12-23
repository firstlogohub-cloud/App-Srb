import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:srb_customer_app/core/data/app_services.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/data/models/booking.dart';
import 'package:srb_customer_app/core/l10n/api_error_text.dart';
import 'package:srb_customer_app/core/l10n/app_strings.dart';
import 'package:srb_customer_app/core/network/api_exception.dart';
import 'package:srb_customer_app/core/state/app_settings.dart';
import 'package:srb_customer_app/core/state/language_sync.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';
import 'package:srb_customer_app/core/storage/session_manager.dart';
import 'package:srb_customer_app/core/utils/formatters.dart';
import 'package:srb_customer_app/core/utils/phone_number.dart';
import 'package:srb_customer_app/features/auth/data/auth_service.dart';
import 'package:srb_customer_app/features/bookings/data/booking_models.dart';

import 'support/fake_api.dart';

class FaultyStorage extends MemoryStorage {
  bool failWrites = false;
  bool failDeletes = false;

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw PlatformException(code: 'write');
    await super.write(key, value);
  }

  @override
  Future<void> delete(String key) async {
    if (failDeletes) throw PlatformException(code: 'delete');
    await super.delete(key);
  }
}

void main() {
  const create = 'POST branches/6/bookings';
  late FakeApi api;
  late FaultyStorage storage;
  late AppServices services;
  late List<AppNotice> notices;

  setUp(() {
    api = FakeApi();
    storage = FaultyStorage();
    services = fakeServices(api, storage);
    notices = [];
  });

  Future<void> idle() => Future<void>.delayed(const Duration(milliseconds: 60));

  Future<AppStore> signedIn({AppServices? using}) async {
    final store = AppStore(using ?? services)..onNotice = notices.add;
    await store.sendOtp('0500000001');
    await store.verifyOtp('123456');
    store.enterSalon(6);
    await idle();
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

  Set<Object?> keys() =>
      api.calls(create).map((r) => r.headers['Idempotency-Key']).toSet();

  Iterable<String> attempts() =>
      storage.values.keys.where((k) => k.contains('booking_attempt'));

  void age() {
    for (final key in attempts().toList()) {
      storage.values[key] = storage.values[key]!.replaceAllMapped(
        RegExp('"sent_at":"[^"]+"'),
        (_) => '"sent_at":"2020-01-01T00:00:00"',
      );
    }
  }

  group('F1 duplicate booking', () {
    for (final status in const ['cancelled', 'rejected', 'completed']) {
      test('a replay answered $status sends nothing more', () async {
        final store = await signedIn();
        api.overrides[create] = lose;
        await expectLater(store.createBooking(6, want(12)), throwsException);
        api.overrides[create] = (_) =>
            FakeResponse(201, FakeApi.booking('6-70', status: status));
        final shown = await store.createBooking(6, want(12));
        expect(shown.ref, '6-70');
        expect(api.calls(create), hasLength(2));
        expect(keys(), hasLength(1));
      });
    }

    test('a replay answered with a new status sends nothing more', () async {
      final store = await signedIn();
      api.overrides[create] = lose;
      await expectLater(store.createBooking(6, want(12)), throwsException);
      final held = FakeApi.booking('6-70', status: 'on_hold', start: '12:00');
      api.overrides[create] = (_) => FakeResponse(201, held);
      api.overrides['GET bookings/6-70'] = (_) => held;
      for (var i = 0; i < 3; i++) {
        final shown = await store.createBooking(6, want(12));
        expect(shown.status, BookingStatus.unknown);
      }
      expect(api.calls(create), hasLength(2));
      expect(keys(), hasLength(1));
      expect(attempts(), hasLength(1));
      held['status'] = 'confirmed';
      final settled = await store.createBooking(6, want(12));
      expect(settled.status, BookingStatus.confirmed);
      expect(api.calls(create), hasLength(2));
      expect(attempts(), isEmpty);
    });

    test('an unreadable success stays pending', () async {
      final store = await signedIn();
      api.overrides[create] = (_) => const FakeResponse(201, {'ok': 1});
      await expectLater(
        store.createBooking(6, want(12)),
        throwsA(
          isA<ApiException>().having((e) => e.outcomeUnknown, 'unknown', true),
        ),
      );
      expect(api.calls(create), hasLength(1));
      expect(attempts(), hasLength(1));
    });

    test('an unreadable booking list blocks a replay', () async {
      final store = await signedIn();
      api.overrides[create] = lose;
      await expectLater(store.createBooking(6, want(12)), throwsException);
      api.overrides['GET bookings'] = (_) => {
        'results': [
          FakeApi.booking('6-80', start: '18:00'),
          {'ref': 'broken'},
        ],
      };
      await expectLater(store.createBooking(6, want(12)), throwsException);
      expect(api.calls(create), hasLength(1));
      expect(attempts(), hasLength(1));
    });

    test('a rejected replay is checked again', () async {
      final store = await signedIn();
      api.overrides[create] = lose;
      await expectLater(store.createBooking(6, want(12)), throwsException);
      api.overrides[create] = (_) {
        api.bookings.add(FakeApi.booking('6-71', start: '12:00'));
        return FakeResponse.error(409, 'slot_unavailable');
      };
      final shown = await store.createBooking(6, want(12));
      expect(shown.ref, '6-71');
      expect(attempts(), isEmpty);
    });

    test('a rate limit on a replay keeps it pending', () async {
      final store = await signedIn();
      api.overrides[create] = lose;
      await expectLater(store.createBooking(6, want(12)), throwsException);
      api.overrides[create] = (_) =>
          FakeResponse.error(429, 'too_many_requests');
      await expectLater(store.createBooking(6, want(12)), throwsException);
      expect(attempts(), hasLength(1));
    });

    test('another booking keeps the first one pending', () async {
      final store = await signedIn();
      api.overrides[create] = lose;
      await expectLater(store.createBooking(6, want(12)), throwsException);
      final firstKey = keys().single;
      age();
      api.overrides.remove(create);
      final restarted = AppStore(fakeServices(api, storage));
      await restarted.restoreSession();
      await restarted.createBooking(6, want(15));
      expect(attempts(), hasLength(1));
      await restarted.createBooking(6, want(12));
      expect(api.calls(create).last.headers['Idempotency-Key'], firstKey);
      expect(attempts(), isEmpty);
      await store.close();
    });

    test('an attempt saved by the previous version is kept', () async {
      final store = await signedIn();
      storage.values['booking_attempt_5'] =
          '{"key":"old-key","link_id":6,"service_ids":[34],'
          '"start":"${at(12).toIso8601String()}","employee_id":null,'
          '"sent_at":"2020-01-01T00:00:00"}';
      await store.createBooking(6, want(12));
      expect(keys(), {'old-key'});
    });

    test('cancelling a booking ends its pending attempt', () async {
      final store = await signedIn();
      api.overrides[create] = (r) {
        api.bookings.add(FakeApi.booking('6-72', start: '12:00'));
        lose(r);
      };
      await expectLater(store.createBooking(6, want(12)), throwsException);
      await store.refreshAccount();
      await store.cancelBooking('6-72');
      expect(attempts(), isEmpty);
    });
  });

  group('F2 sign out', () {
    Map<String, Object?> body(int i) =>
        (api.calls('POST auth/logout').elementAt(i).data as Map).cast();

    test('an expired access token is refreshed first', () async {
      final store = await signedIn();
      api.access = 'newer';
      final result = await store.logout();
      expect(result.outcome, LogoutOutcome.confirmed);
      expect(api.calls('POST auth/token/refresh'), hasLength(1));
      expect(body(1), {'refresh': 'refresh-2'});
      expect(
        api.calls('POST auth/logout').last.headers['Authorization'],
        'Bearer access-2',
      );
      expect(notices, isEmpty);
      expect(storage.values[StorageKeys.refreshToken], isNull);
      expect(storage.values[StorageKeys.accessToken], isNull);
    });

    test('a revoked session counts as ended', () async {
      final store = await signedIn();
      api
        ..access = 'newer'
        ..refresh = 'newer';
      final result = await store.logout();
      expect(result.outcome, LogoutOutcome.sessionAlreadyEnded);
      expect(notices, isEmpty);
      expect(storage.values[StorageKeys.refreshToken], isNull);
    });

    for (final (name, reply) in <(String, FakeHandler)>[
      ('a server error', (_) => FakeResponse.error(500, 'server_error')),
      ('a timeout', lose),
      ('an answer without ok', (_) => {'done': 1}),
      ('ok false', (_) => {'ok': false}),
    ]) {
      test('$name is never reported as success', () async {
        final store = await signedIn();
        api.overrides['POST auth/logout'] = reply;
        final result = await store.logout();
        expect(result.outcome, LogoutOutcome.unconfirmed);
        expect(notices, [AppNotice.signOutUnconfirmed]);
        expect(storage.values[StorageKeys.refreshToken], isNull);
      });
    }

    test('a failed refresh during sign out is reported', () async {
      final store = await signedIn();
      api.access = 'newer';
      api.overrides['POST auth/token/refresh'] = lose;
      final result = await store.logout();
      expect(result.outcome, LogoutOutcome.unconfirmed);
      expect(notices, [AppNotice.signOutUnconfirmed]);
    });

    test('a refresh already running is ended too', () async {
      final store = await signedIn();
      api.access = 'newer';
      final loading = store.refresh();
      while (api.calls('POST auth/token/refresh').isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      final result = await store.logout();
      await loading;
      expect(result.outcome, LogoutOutcome.confirmed);
      expect(api.calls('POST auth/token/refresh'), hasLength(1));
      expect(body(0)['refresh'], api.refresh);
      expect(storage.values[StorageKeys.refreshToken], isNull);
    });

    test('tokens that cannot be deleted are blanked', () async {
      final store = await signedIn();
      storage.failDeletes = true;
      final result = await store.logout();
      expect(result.localCleared, isTrue);
      expect(await fakeServices(api, storage).session.restore(), isFalse);
    });

    test('tokens left on the phone are reported', () async {
      final store = await signedIn();
      storage
        ..failDeletes = true
        ..failWrites = true;
      final result = await store.logout();
      expect(result.localCleared, isFalse);
      expect(notices, [AppNotice.signOutIncompleteOnDevice]);
    });
  });

  test('F3 a failed token save is reported and leaves no old token', () async {
    await signedIn();
    storage.failWrites = true;
    final saved = await services.session.save(
      const AuthTokens(access: 'a', refresh: 'b'),
    );
    expect(saved, isFalse);
    expect(notices, [AppNotice.signInNotSaved]);
    expect(storage.values[StorageKeys.refreshToken], isNull);
    expect(services.session.tokens?.refresh, 'b');
  });

  group('F4 language', () {
    setUp(() {
      api.overrides['PATCH me'] = (r) => {
        ...api.profile,
        'language': (r.data as Map)['language'] ?? 'en',
      };
    });

    test('a choice made before sign in reaches the server', () async {
      final store = AppStore(services);
      await store.saveLanguage('ar');
      expect(api.requests, isEmpty);
      await store.sendOtp('0500000001');
      await store.verifyOtp('123456');
      await idle();
      expect(api.calls('PATCH me').single.data, {'language': 'ar'});
      expect(store.customer?.language, 'ar');
    });

    test('a failed save is sent again later', () async {
      final store = await signedIn();
      final working = api.overrides['PATCH me']!;
      api.overrides['PATCH me'] = lose;
      await store.saveLanguage('ar');
      api.overrides['PATCH me'] = working;
      await store.refresh();
      await idle();
      expect(store.customer?.language, 'ar');
    });

    for (final (chosen, arabicAfter) in const [(false, false), (true, true)]) {
      test('server language with a saved choice: $chosen', () async {
        final settings = AppSettings(isArabic: true);
        final store = AppStore(services);
        bindLanguage(store, settings, storage, chosen: chosen);
        await store.sendOtp('0500000001');
        await store.verifyOtp('123456');
        await idle();
        expect(settings.isArabic, arabicAfter);
        expect(api.calls('PATCH me'), hasLength(chosen ? 1 : 0));
      });
    }
  });

  group('F6 country code', () {
    for (final (raw, code, phone) in const [
      ('0542756336', '+966', '0542756336'),
      ('542756336', '+966', '0542756336'),
      ('٠٥٤٢٧٥٦٣٣٦', '+966', '0542756336'),
      ('+966 54 275 6336', '+966', '0542756336'),
      ('00966542756336', '+966', '0542756336'),
      ('+9660542756336', '+966', '0542756336'),
      ('+971501234567', '+971', '501234567'),
      ('00201001234567', '+20', '1001234567'),
      ('+1 415 555 2671', '+1', '4155552671'),
      ('+447911123456', '+44', '7911123456'),
      ('+96512345678', '+965', '12345678'),
    ]) {
      test('$raw is sent as $code', () async {
        final store = AppStore(services);
        expect(store.validatePhone(raw), isNull);
        await store.sendOtp(raw);
        await store.sendOtp(store.phone);
        for (final call in api.calls('POST auth/otp/request')) {
          expect(call.data, {'country_code': code, 'phone': phone});
        }
        await store.verifyOtp('123456');
        expect(api.calls('POST auth/otp/verify').single.data, {
          'country_code': code,
          'phone': phone,
          'code': '123456',
        });
      });
    }

    test('wrong numbers are refused', () {
      for (final raw in const ['0412345678', '12345', '+0501234567', '+9711']) {
        expect(PhoneNumber.tryParse(raw), isNull, reason: raw);
      }
    });

    test('foreign numbers display and edit correctly', () async {
      expect(AppFormatters.phone('+971501234567'), '+971501234567');
      final store = AppStore(services);
      await store.sendOtp('+971501234567');
      expect(store.editablePhone, '+971501234567');
    });
  });

  group('F7 partial data', () {
    const paths = {
      'branches/6': SalonResource.details,
      'branches/6/services': SalonResource.services,
      'branches/6/employees': SalonResource.employees,
      'branches/6/packages': SalonResource.offers,
      'my-packages': SalonResource.packages,
    };
    for (final MapEntry(key: path, value: resource) in paths.entries) {
      test('$path can fail alone', () async {
        api.overrides['GET $path'] = (_) =>
            FakeResponse.error(500, 'server_error');
        final store = await signedIn();
        expect(store.loadError, isNull);
        expect(store.resourceError(resource), isNotNull);
        for (final other in SalonResource.values) {
          if (other != resource) expect(store.resourceError(other), isNull);
        }
        final catalog = store.catalog!;
        expect(catalog.contact != null, resource != SalonResource.details);
        expect(catalog.hasServices, resource != SalonResource.services);
        expect(catalog.hasStaff, resource != SalonResource.employees);
        expect(catalog.hasPlans, resource != SalonResource.offers);
        api.overrides.clear();
        expect(await store.refresh(), isNull);
        expect(store.resourceError(resource), isNull);
      });
    }

    test('one bad service does not hide the others', () async {
      api.overrides['GET branches/6/services'] = (_) => {
        'results': [
          {'id': 1, 'name': 'a', 'price': '1.00', 'duration_minutes': 5},
          {'id': 2, 'name': 'b', 'price': '1.00', 'duration_minutes': null},
        ],
      };
      final store = await signedIn();
      expect(store.catalog!.services.single.id, 1);
      expect(store.resourceError(SalonResource.services), isNotNull);
    });

    test('a failed refresh keeps the data already shown', () async {
      final store = await signedIn();
      api.overrides['GET branches/6/services'] = (_) =>
          FakeResponse.error(500, 'server_error');
      expect(await store.refresh(), isNotNull);
      expect(store.catalog!.services, isNotEmpty);
      expect(store.resourceError(SalonResource.services), isNull);
    });
  });

  test(
    'F8 and F14 availability asks for 15 minutes with plain commas',
    () async {
      await signedIn();
      await services.bookings.availability(
        6,
        AvailabilityQuery(date: at(12), serviceIds: const [34, 33]),
      );
      await services.bookings.quote(6, const [1, 2]);
      final availability = api.calls('GET branches/6/availability').single;
      expect(availability.uri.query, contains('step=15'));
      expect(availability.uri.query, contains('service_ids=34,33'));
      expect(
        api.calls('GET branches/6/quote').single.uri.query,
        startsWith('service_ids=1,2&_='),
      );
    },
  );

  for (final code in const ['forbidden', 'too_many_requests']) {
    test('F9 a first try refused with $code does not block', () async {
      final store = await signedIn();
      api.overrides[create] = (_) =>
          FakeResponse.error(code == 'forbidden' ? 403 : 429, code);
      await expectLater(store.createBooking(6, want(12)), throwsException);
      expect(attempts(), isEmpty);
      api.overrides.clear();
      await store.createBooking(6, want(13));
      expect(api.calls(create), hasLength(2));
    });
  }

  test('F10 finished bookings are never upcoming', () async {
    api.overrides['GET bookings'] = (r) => {
      'results': r.queryParameters['scope'] == 'past'
          ? <Object>[]
          : [
              FakeApi.booking('6-1', status: 'rejected', start: '09:00'),
              FakeApi.booking('6-2', status: 'cancelled', start: '10:00'),
              FakeApi.booking('6-3', status: 'completed', start: '11:00'),
              FakeApi.booking('6-4', status: 'confirmed', start: '12:00'),
              FakeApi.booking('6-5', status: 'on_hold', start: '13:00'),
            ],
    };
    final store = await signedIn();
    expect(store.upcomingBookings().map((b) => b.ref), ['6-4', '6-5']);
    expect(store.pastBookings().map((b) => b.ref), ['6-3', '6-2', '6-1']);
  });

  for (final arabic in const [true, false]) {
    final t = AppStrings(arabic);

    test('F16 validation reasons are shown, Arabic $arabic', () {
      final error = ApiException.fromResponse(400, {
        'code': 'validation_error',
        'message': 'Main',
        'details': {
          'name': ['Too short'],
          'other': 'Wrong',
        },
      });
      expect(apiErrorText(t, error), 'Main\nToo short\nWrong');
    });

    test('F17 no promise of no duplicates, Arabic $arabic', () {
      expect(t.outcomeUnknown, isNot(contains('twice')));
      expect(t.outcomeUnknown, isNot(contains('لن يتكرر')));
      expect(t.outcomeUnknown, contains(arabic ? 'معلّق' : 'pending'));
    });
  }
}
