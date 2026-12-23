import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:srb_customer_app/core/config/app_config.dart';
import 'package:srb_customer_app/core/data/app_services.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/network/api_exception.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';
import 'package:srb_customer_app/core/storage/session_manager.dart';
import 'package:srb_customer_app/features/auth/data/auth_models.dart';
import 'package:srb_customer_app/features/notifications/data/device_service.dart';

import 'package:srb_customer_app/features/bookings/data/booking_service.dart';

import 'support/fake_api.dart';

void main() {
  late FakeApi api;
  late MemoryStorage storage;
  late AppServices services;

  setUp(() {
    api = FakeApi();
    storage = MemoryStorage();
    services = fakeServices(api, storage);
  });

  Future<void> signIn() => services.auth.verifyOtp(
    const OtpVerifyRequest(
      otp: OtpRequest(countryCode: '+966', phone: '0500000001'),
      code: '123456',
    ),
  );

  Matcher failsWith(ApiFailureKind kind) =>
      throwsA(isA<ApiException>().having((e) => e.kind, 'kind', kind));

  test('rejects insecure base urls', () {
    expect(() => AppConfig.secureBaseUrl('http://x.com'), throwsArgumentError);
    expect(AppConfig.secureBaseUrl('https://x.com/v1'), 'https://x.com/v1/');
  });

  test('otp requests carry the documented body and no token', () async {
    final ticket = await services.auth.requestOtp(
      const OtpRequest(countryCode: '+966', phone: '0542756336'),
    );
    final request = api.requests.single;
    expect(request.data, {'country_code': '+966', 'phone': '0542756336'});
    expect(request.headers['Authorization'], isNull);
    expect(request.headers['Accept-Language'], 'en');
    expect(request.uri.toString(), '${testConfig.baseUrl}auth/otp/request/');
    expect((ticket.expiresIn, ticket.resendAfter), (300, 60));
  });

  test('stores tokens after verification and sends them', () async {
    await signIn();
    expect(storage.values[StorageKeys.accessToken], 'access-1');
    expect(storage.values[StorageKeys.refreshToken], 'refresh-1');
    await services.profile.me();
    expect(api.requests.last.headers['Authorization'], 'Bearer access-1');
  });

  test('every read has its own address so no shared copy is served', () async {
    await signIn();
    await services.bookings.list(BookingScope.all);
    await services.bookings.list(BookingScope.all);
    final keys = api
        .calls('GET bookings')
        .map((r) => r.uri.queryParameters['_'])
        .toSet();
    expect(keys, hasLength(2));
    expect(keys, isNot(contains(null)));
    expect(api.requests.first.uri.queryParameters, isEmpty);
  });

  test('parallel expired calls share one refresh', () async {
    await signIn();
    api.access = 'rotated';
    await Future.wait([
      services.profile.me(),
      services.branches.branches(),
      services.branches.services(6),
    ]);
    expect(api.calls('POST auth/token/refresh').length, 1);
    expect(storage.values[StorageKeys.refreshToken], api.refresh);
  });

  test('a rejected refresh ends the session once', () async {
    var expired = 0;
    services.session.onExpired = () => expired++;
    await signIn();
    api
      ..access = 'other'
      ..refresh = 'other';
    await expectLater(
      Future.wait([services.profile.me(), services.branches.branches()]),
      throwsA(isA<ApiException>()),
    );
    await Future<void>.delayed(Duration.zero);
    expect(expired, 1);
    expect(services.session.tokens, isNull);
    expect(storage.values, isEmpty);
  });

  test('a network failure during refresh keeps the session', () async {
    await signIn();
    api.access = 'other';
    api.overrides['POST auth/token/refresh'] = (r) =>
        throw DioException.connectionError(requestOptions: r, reason: 'off');
    await expectLater(
      services.profile.me(),
      failsWith(ApiFailureKind.connection),
    );
    expect(services.session.tokens, isNotNull);
  });

  test('a repeated invalid token is retried only once', () async {
    await signIn();
    api.overrides['GET me'] = (_) => FakeResponse.error(401, 'invalid_token');
    await expectLater(
      services.profile.me(),
      failsWith(ApiFailureKind.unauthorized),
    );
    expect(api.calls('GET me').length, 2);
    expect(services.session.tokens, isNull);
  });

  for (final (status, kind) in const [
    (400, ApiFailureKind.validation),
    (403, ApiFailureKind.forbidden),
    (404, ApiFailureKind.notFound),
    (409, ApiFailureKind.conflict),
    (429, ApiFailureKind.rateLimited),
    (500, ApiFailureKind.server),
  ]) {
    test('maps HTTP $status', () async {
      await signIn();
      api.overrides['GET me'] = (_) =>
          FakeResponse.error(status, 'some_code', 'Message');
      await expectLater(
        services.profile.me(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', kind)
              .having((e) => e.code, 'code', 'some_code')
              .having((e) => e.message, 'message', 'Message'),
        ),
      );
    });
  }

  test('maps timeouts and unexpected bodies', () async {
    await signIn();
    api.overrides['GET me'] = (r) => throw DioException.receiveTimeout(
      timeout: const Duration(seconds: 1),
      requestOptions: r,
    );
    await expectLater(services.profile.me(), failsWith(ApiFailureKind.timeout));
    api.overrides['GET me'] = (_) => const FakeResponse(200, ['unexpected']);
    await expectLater(
      services.profile.me(),
      failsWith(ApiFailureKind.unexpectedFormat),
    );
  });

  test('logout clears tokens even when the server fails', () async {
    await signIn();
    api.overrides['POST auth/logout'] = (_) =>
        FakeResponse.error(500, 'server_error');
    final store = AppStore(services);
    await store.logout();
    expect(storage.values, isEmpty);
    expect(api.calls('POST auth/logout').single.data, {'refresh': 'refresh-1'});
    await store.close();
  });

  test('restores a saved session', () async {
    await services.session.save(
      const AuthTokens(access: 'access-1', refresh: 'refresh-1'),
    );
    await storage.write(StorageKeys.lastLinkId, '6');
    final store = AppStore(fakeServices(api, storage));
    expect(await store.restoreSession(), SignInDestination.app);
    expect(store.customer?.name, 'Mohammed Alotaibi');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(store.catalog?.policyHours, 24);
    await store.close();
  });

  test('without a saved session goes to sign in', () async {
    expect(await AppStore(services).restoreSession(), SignInDestination.phone);
    expect(api.requests, isEmpty);
  });

  test('device registration sends the documented fields', () async {
    await signIn();
    await services.devices.register(
      const DeviceRegistration(
        fcmToken: 'token',
        platform: 'android',
        appVersion: '1.0.0',
      ),
    );
    expect(api.requests.last.data, {
      'fcm_token': 'token',
      'platform': 'android',
      'app_version': '1.0.0',
    });
  });

  test('logs hold no tokens, codes, phones or booking ids', () async {
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
    addTearDown(() => debugPrint = original);
    Future<void> use(AppEnvironment environment) async {
      final app = AppServices.create(
        config: AppConfig(
          environment: environment,
          baseUrl: testConfig.baseUrl,
        ),
        storage: MemoryStorage(),
        languageCode: () => 'en',
        adapter: api..bookings.add(FakeApi.booking('6-4242')),
      );
      await app.auth.verifyOtp(
        const OtpVerifyRequest(
          otp: OtpRequest(countryCode: '+966', phone: '0500000001'),
          code: '123456',
        ),
      );
      await app.bookings.details('6-4242');
    }

    await use(AppEnvironment.production);
    expect(logs, isEmpty);
    await use(AppEnvironment.development);
    expect(logs, hasLength(2));
    final text = logs.join();
    for (final secret in [
      'access-1',
      'refresh-1',
      '123456',
      '0500000001',
      '4242',
      'Mohammed',
    ]) {
      expect(text, isNot(contains(secret)));
    }
  });
}
