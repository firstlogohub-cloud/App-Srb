import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  }

  Future<void> chooseOffer(WidgetTester tester, AppStore store) async {
    store.openTab(AppTab.packages, packages: PackagesSegment.shop);
    await settle(tester);
    await tapText(tester, 'Choose package');
  }

  const requestCall = 'POST branches/6/packages/1/request';

  testWidgets('a request is sent, shown as pending and cancelled', (
    tester,
  ) async {
    final api = FakeApi();
    final store = await open(tester, api);
    await chooseOffer(tester, store);
    await tapText(tester, 'Send request');
    expect(api.calls(requestCall).single.data, {'payment_method': 'salon'});
    expect(find.text('Request sent'), findsOneWidget);
    await tapText(tester, 'View my packages');
    expect(find.text('Groom Package'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.textContaining('Order no. 1 · SAR 150'), findsOneWidget);
    await tapText(tester, 'Details');
    await tapText(tester, 'Cancel request');
    expect(api.calls('POST package-requests/1/cancel'), hasLength(1));
    expect(find.text('Package request cancelled'), findsOneWidget);
    expect(find.text('Groom Package'), findsNothing);
    await finish(tester);
  });

  testWidgets('pay now sends the choice and never claims a payment', (
    tester,
  ) async {
    final api = FakeApi();
    final store = await open(tester, api);
    await chooseOffer(tester, store);
    await tapText(tester, 'Pay now');
    await tapText(tester, 'Continue to payment');
    expect(find.textContaining('nothing is charged'), findsOneWidget);
    await tapText(tester, 'Send request');
    expect(api.calls(requestCall).single.data, {'payment_method': 'online'});
    expect(find.text('Request sent'), findsOneWidget);
    expect(find.text('Paid and activated'), findsNothing);
    await finish(tester);
  });

  testWidgets('a second request for the package shows the reason', (
    tester,
  ) async {
    final api = FakeApi()..addPackageRequest();
    final store = await open(tester, api);
    expect(find.textContaining('Package request pending'), findsOneWidget);
    await chooseOffer(tester, store);
    await tapText(tester, 'Send request');
    expect(find.text('You already have a pending request.'), findsOneWidget);
    expect(find.text('Request sent'), findsNothing);
    await finish(tester);
  });

  testWidgets('a lost reply is found and not sent twice', (tester) async {
    final api = FakeApi();
    api.overrides[requestCall] = (_) {
      api.addPackageRequest();
      return const FakeResponse(502, 'bad gateway');
    };
    final store = await open(tester, api);
    await chooseOffer(tester, store);
    await tapText(tester, 'Send request');
    expect(find.text('Request sent'), findsOneWidget);
    expect(api.calls(requestCall), hasLength(1));
    await finish(tester);
  });

  testWidgets('salon decisions appear while the app is open', (tester) async {
    final api = FakeApi();
    final request = api.addPackageRequest();
    final store = await open(tester, api);
    expect(find.textContaining('Package request pending'), findsOneWidget);
    request['status'] = 'rejected';
    request['decided_at'] = '${FakeApi.date(0)}T12:00:00';
    await tester.pump(BookingUpdates.interval);
    await settle(tester);
    expect(find.textContaining('Package request pending'), findsNothing);
    store.openTab(AppTab.packages, packages: PackagesSegment.mine);
    await settle(tester);
    expect(find.text('Declined'), findsOneWidget);
    request['status'] = 'done';
    await tester.runAsync(store.refreshAccount);
    await settle(tester);
    expect(find.text('Groom Package'), findsNothing);
    await finish(tester);
  });

  testWidgets('contact buttons open the links from the server', (tester) async {
    final opened = <String>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      opened.add((call.arguments as Map)['url'] as String);
      return true;
    });
    final api = FakeApi();
    final store = await open(tester, api);
    store.setTab(AppTab.account);
    await settle(tester);
    for (final label in ['Call', 'WhatsApp', 'Directions']) {
      await tapText(tester, 'Contact the salon');
      await tapText(tester, label);
    }
    expect(opened, [
      'tel:+966112345671',
      'https://wa.me/966511111111',
      'https://www.google.com/maps?q=24.7,46.7',
    ]);
    api.contact = {
      ...api.contact,
      'phone': '',
      'phone_url': '',
      'whatsapp': 'x',
      'whatsapp_url': 'javascript:alert(1)',
    };
    await tester.runAsync(store.refresh);
    await settle(tester);
    await tapText(tester, 'Contact the salon');
    expect(find.text('Call'), findsNothing);
    await tapText(tester, 'WhatsApp');
    expect(opened, hasLength(3));
    expect(find.text('Copied'), findsOneWidget);
    await finish(tester);
  });
}
