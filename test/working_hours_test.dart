import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:srb_customer_app/app.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/data/models/day_hours.dart';
import 'package:srb_customer_app/core/l10n/app_strings.dart';
import 'package:srb_customer_app/core/network/api_response.dart';
import 'package:srb_customer_app/core/state/app_settings.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';
import 'package:srb_customer_app/core/utils/formatters.dart';
import 'package:srb_customer_app/features/packages/data/package_models.dart';
import 'package:srb_customer_app/features/packages/models/package_view.dart';
import 'package:srb_customer_app/features/salons/models/opening_hours_text.dart';

import 'support/fake_api.dart';

const _days = [
  'saturday',
  'sunday',
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
];

List<Map<String, dynamic>> _week({bool fridayOpen = false}) => [
  for (final day in _days)
    if (day == 'friday' && !fridayOpen)
      {'day': day, 'open': false, 'start': null, 'end': null}
    else
      {'day': day, 'open': true, 'start': '09:00', 'end': '23:00'},
];

void main() {
  setUpAll(() => initializeDateFormatting());

  String text(List<DayHours> week, {bool arabic = false}) =>
      openingHoursText(week, AppStrings(arabic), AppFormatters(arabic));

  Future<AppStore> loaded(FakeApi api) async {
    final storage = MemoryStorage()
      ..values[StorageKeys.accessToken] = api.access
      ..values[StorageKeys.refreshToken] = api.refresh
      ..values[StorageKeys.lastLinkId] = '6';
    final store = AppStore(fakeServices(api, storage));
    await store.restoreSession();
    while (store.loading) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    return store;
  }

  test('days with the same hours are grouped', () async {
    final store = await loaded(FakeApi()..workingHours = _week());
    final week = store.catalog!.workingHours;
    expect(text(week), 'Sat to Thu 9:00 AM – 11:00 PM, Fri Closed');
    expect(
      text(week, arabic: true),
      'من السبت إلى الخميس 9:00 ص – 11:00 م، الجمعة مغلق',
    );
  });

  test('one schedule for the whole week reads as daily', () async {
    final store = await loaded(
      FakeApi()..workingHours = _week(fridayOpen: true),
    );
    expect(text(store.catalog!.workingHours), 'Daily 9:00 AM – 11:00 PM');
  });

  test('missing hours stay not set and keep the branch readable', () async {
    final store = await loaded(FakeApi());
    expect(text(store.catalog!.workingHours), 'Not set');
    expect(store.catalog!.contact, isNotNull);
  });

  testWidgets('the home tab shows the hours', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = (await tester.runAsync(
      () => loaded(FakeApi()..workingHours = _week()),
    ))!;
    await tester.pumpWidget(
      SrbApp(
        store: store,
        settings: AppSettings(isArabic: false),
        initialRoute: '/app',
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Opening hours: Sat to Thu 9:00 AM – 11:00 PM, Fri Closed'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  Map<String, dynamic> package(List<Map<String, dynamic>> items) => {
    'id': '10-1',
    'link_id': 10,
    'salon_name': 'Salon',
    'name': 'Twenty',
    'kind': 'sessions',
    'status': 'active',
    'purchased_at': '2026-12-16',
    'expires_at': '2027-02-14',
    'total_sessions': 20,
    'remaining_sessions': 18,
    'items': items,
  };

  PackageView view(List<Map<String, dynamic>> items) => PackageView.of(
    OwnedPackageDto.fromJson(JsonReader(package(items))).toSubscription(),
    const AppStrings(false),
    const AppFormatters(false),
  );

  test('a single item without counts uses the package totals', () {
    final item = view([
      {'service_id': 1, 'name': 'Haircut'},
    ]).items.single;
    expect(item.text, const AppStrings(false).leftOf(a: 18, b: 20));
    expect(item.fraction, 0.9);
  });

  test('several items without counts claim no count of their own', () {
    final items = view([
      {'service_id': 1, 'name': 'Haircut'},
      {'service_id': 2, 'name': 'Beard'},
    ]).items;
    expect(items.map((i) => i.text), ['', '']);
  });
}
