import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:srb_customer_app/app.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/state/app_settings.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';
import 'package:srb_customer_app/features/shell/widgets/booking_updates.dart';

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

  Future<AppStore> open(WidgetTester tester, FakeApi api) async {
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
    return store;
  }

  testWidgets('a salon confirmation appears while the app is open', (
    tester,
  ) async {
    final api = FakeApi()..bookings.add(FakeApi.booking('6-1'));
    await open(tester, api);
    expect(find.text('Awaiting confirmation'), findsOneWidget);
    api.bookings.single['status'] = 'confirmed';
    await tester.pump(BookingUpdates.interval);
    await settle(tester);
    expect(find.text('Awaiting confirmation'), findsNothing);
    expect(find.text('Confirmed'), findsOneWidget);
    final calls = api.calls('GET bookings').length;
    await tester.pump(BookingUpdates.interval * 2);
    await settle(tester);
    expect(api.calls('GET bookings').length, calls);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('opening the bookings tab loads the latest status', (
    tester,
  ) async {
    final api = FakeApi()
      ..bookings.add(FakeApi.booking('6-1', status: 'confirmed'));
    final store = await open(tester, api);
    final calls = api.calls('GET bookings').length;
    store.setTab(AppTab.bookings);
    await settle(tester);
    expect(api.calls('GET bookings').length, greaterThan(calls));
    await tester.pumpWidget(const SizedBox());
  });
}
