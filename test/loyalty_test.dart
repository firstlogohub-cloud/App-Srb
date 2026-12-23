import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:srb_customer_app/app.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/state/app_settings.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';

import 'support/fake_api.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<AppStore> openAccount(WidgetTester tester, FakeApi api) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final storage = MemoryStorage()
      ..values[StorageKeys.accessToken] = api.access
      ..values[StorageKeys.refreshToken] = api.refresh
      ..values[StorageKeys.lastLinkId] = '6';
    final store = AppStore(fakeServices(api, storage));
    await tester.pumpWidget(
      SrbApp(store: store, settings: AppSettings(isArabic: false)),
    );
    await settle(tester);
    store.setTab(AppTab.account);
    await settle(tester);
    return store;
  }

  testWidgets('shows balance, tier and filtered, paged history', (
    tester,
  ) async {
    final api = FakeApi()..loyaltyEnabled = true;
    await openAccount(tester, api);
    await tester.tap(find.text('535 pts'));
    await settle(tester);
    expect(find.text('535'), findsOneWidget);
    expect(find.text('Silver · 965 points to Gold'), findsOneWidget);
    expect(find.text('Worth SAR 50 off at the salon'), findsOneWidget);
    expect(
      find.text('Every SAR 1 you pay = 1 point · 100 points = SAR 10'),
      findsOneWidget,
    );
    expect(find.text('+130'), findsOneWidget);
    await tester.ensureVisible(find.text('Show more'));
    await tester.tap(find.text('Show more'));
    await settle(tester);
    expect(find.text('−50'), findsOneWidget);
    expect(find.text('Show more'), findsNothing);
    expect(
      api.calls('GET branches/6/loyalty/history').last.queryParameters,
      allOf(containsPair('limit', 20), containsPair('offset', 1)),
    );
    await tester.tap(find.text('Used'));
    await settle(tester);
    expect(find.text('+130'), findsNothing);
    expect(find.text('−50'), findsOneWidget);
  });

  testWidgets('a failed history load can be retried', (tester) async {
    final api = FakeApi()..loyaltyEnabled = true;
    api.overrides['GET branches/6/loyalty/history'] = (_) =>
        FakeResponse.error(500, 'server_error');
    await openAccount(tester, api);
    await tester.tap(find.text('535 pts'));
    await settle(tester);
    expect(find.text('How do I use my points?'), findsOneWidget);
    api.overrides.clear();
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('+130'), findsOneWidget);
  });

  testWidgets('a missing loyalty endpoint shows no invented balance', (
    tester,
  ) async {
    final api = FakeApi();
    api.overrides['GET loyalty'] = (_) =>
        const FakeResponse(404, '<html></html>');
    final store = await openAccount(tester, api);
    expect(find.text('— pts'), findsOneWidget);
    expect(find.text('Rukn Salon'), findsWidgets);
    expect(store.loadError, isNull);
    expect(store.state.resourceErrors, isEmpty);
  });

  testWidgets('a salon without a program shows no points', (tester) async {
    await openAccount(tester, FakeApi());
    expect(find.text('Loyalty points'), findsNothing);
  });

  test('sign-in works when verify returns only the tokens', () async {
    final api = FakeApi();
    api.overrides['POST auth/otp/verify'] = (_) => {
      'access': api.access,
      'refresh': api.refresh,
    };
    final store = AppStore(fakeServices(api));
    await store.sendOtp('0500000001');
    expect(await store.verifyOtp('123456'), SignInDestination.pickSalon);
    expect(store.customer?.id, 5);
    expect(store.salons, hasLength(1));
  });

  test('verification sends the language only when it was chosen', () async {
    final api = FakeApi();
    final store = AppStore(fakeServices(api));
    await store.sendOtp('0500000001');
    await store.verifyOtp('123456');
    final unchosen = api.calls('POST auth/otp/verify').single.data as Map;
    expect(unchosen.containsKey('language'), isFalse);
    await store.logout();
    store.preferredLanguage = 'ar';
    await store.sendOtp('0500000001');
    await store.verifyOtp('123456');
    final chosen = api.calls('POST auth/otp/verify').last.data as Map;
    expect(chosen['language'], 'ar');
  });
}
