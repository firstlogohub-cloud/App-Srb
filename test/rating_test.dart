import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:srb_customer_app/app.dart';
import 'package:srb_customer_app/common/widgets/star_rating.dart';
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

  Future<(AppStore, FakeApi)> open(
    WidgetTester tester, {
    int day = -3,
    int reward = 0,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FakeApi()
      ..loyaltyEnabled = true
      ..bookings.add(
        FakeApi.booking('6-3', status: 'completed', day: day)
          ..['rating_reward_points'] = reward,
      );
    if (day < -30) {
      api.overrides['GET ratings/pending'] = (_) => {'results': <Object>[]};
    }
    final storage = MemoryStorage()
      ..values[StorageKeys.accessToken] = api.access
      ..values[StorageKeys.refreshToken] = api.refresh
      ..values[StorageKeys.lastLinkId] = '6';
    final store = AppStore(fakeServices(api, storage));
    await tester.pumpWidget(
      SrbApp(store: store, settings: AppSettings(isArabic: false)),
    );
    await settle(tester);
    return (store, api);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  }

  Finder star(int n) => find.bySemanticsLabel('$n / 5');

  Future<void> send(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Send rating'));
    await tester.tap(find.text('Send rating'));
    await settle(tester);
  }

  testWidgets('a rating is sent, rewarded and shown', (tester) async {
    final (store, api) = await open(tester, reward: 10);
    expect(find.text('Get 10 loyalty points for rating'), findsOneWidget);
    await tester.tap(star(4).first);
    await settle(tester);
    expect(find.text('What did you like?'), findsOneWidget);
    await tester.tap(find.text('Cleanliness'));
    await tester.tap(star(2).last);
    await settle(tester);
    expect(find.text('What can we improve?'), findsOneWidget);
    expect(find.text('Cleanliness'), findsNothing);
    await tester.tap(find.text('Waiting time'));
    await tester.enterText(find.byType(TextField), ' Slow ');
    await settle(tester);
    await send(tester);
    expect(api.calls('POST bookings/6-3/rating').single.data, {
      'stars': 2,
      'tags': ['waiting'],
      'comment': 'Slow',
    });
    expect(find.textContaining('We added 10 points'), findsOneWidget);
    expect(find.text('How was your visit?'), findsNothing);
    store.openTab(AppTab.bookings, bookings: BookingsSegment.past);
    await settle(tester);
    expect(find.byType(StarRow), findsOneWidget);
    expect(find.text('Awaiting your rating'), findsNothing);
    await finish(tester);
  });

  testWidgets('a rejected rating keeps the sheet open with the reason', (
    tester,
  ) async {
    final (store, api) = await open(tester);
    expect(find.textContaining('loyalty points for rating'), findsNothing);
    api.overrides['POST bookings/6-3/rating'] = (_) =>
        FakeResponse.error(409, 'not_rateable', 'Visit not completed.');
    await tester.tap(star(5).first);
    await settle(tester);
    await send(tester);
    expect(find.text('Visit not completed.'), findsOneWidget);
    expect(store.ratingOf('6-3'), isNull);
    await finish(tester);
  });

  testWidgets('a lost reply is confirmed from the booking', (tester) async {
    final (store, api) = await open(tester, reward: 10);
    api.overrides['POST bookings/6-3/rating'] = (_) {
      api.bookings.single
        ..['can_rate'] = false
        ..['rating'] = {'stars': 5, 'comment': '', 'points_awarded': 10};
      return const FakeResponse(502, 'bad gateway');
    };
    await tester.tap(star(5).first);
    await settle(tester);
    await send(tester);
    expect(find.textContaining('We added 10 points'), findsOneWidget);
    expect(store.ratingOf('6-3')?.stars, 5);
    await finish(tester);
  });

  testWidgets('rating works when the quick options fail', (tester) async {
    final (store, api) = await open(tester);
    api.overrides['GET ratings/options'] = (_) =>
        FakeResponse.error(500, 'server_error');
    await tester.tap(star(3).first);
    await settle(tester);
    await send(tester);
    expect(api.calls('POST bookings/6-3/rating').single.data, {'stars': 3});
    expect(store.ratingOf('6-3')?.stars, 3);
    await finish(tester);
  });

  testWidgets('stars are required', (tester) async {
    final (store, _) = await open(tester);
    store.openTab(AppTab.bookings, bookings: BookingsSegment.past);
    await settle(tester);
    await tester.tap(find.text('Awaiting your rating'));
    await settle(tester);
    await tester.tap(find.text('Rate this visit'));
    await settle(tester);
    await send(tester);
    expect(find.text('Pick a star rating first'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the prompt can be hidden and skips old visits', (tester) async {
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Later'));
    await settle(tester);
    expect(find.text('How was your visit?'), findsNothing);
    await finish(tester);
    await open(tester, day: -40);
    expect(find.text('How was your visit?'), findsNothing);
    await finish(tester);
  });
}
