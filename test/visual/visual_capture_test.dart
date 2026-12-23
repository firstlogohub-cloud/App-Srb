import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:srb_customer_app/app.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/data/models/subscription.dart';
import 'package:srb_customer_app/core/pending/pending_backend.dart';
import 'package:srb_customer_app/features/account/widgets/contact_salon_sheet.dart';
import 'package:srb_customer_app/core/state/app_settings.dart';
import 'package:srb_customer_app/features/ratings/data/rating_models.dart';
import 'package:srb_customer_app/features/ratings/widgets/rate_visit_sheet.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';
import 'package:srb_customer_app/features/account/widgets/logout_sheet.dart';
import 'package:srb_customer_app/features/account/widgets/switch_salon_sheet.dart';
import 'package:srb_customer_app/features/dev_tools/widgets/dev_tools_sheet.dart';
import 'package:srb_customer_app/features/packages/widgets/package_details_sheet.dart';
import 'package:srb_customer_app/features/bookings/widgets/booking_details_sheet.dart';
import 'package:srb_customer_app/features/bookings/widgets/cancel_booking_sheet.dart';
import 'package:srb_customer_app/routing/app_routes.dart';

import '../support/fake_api.dart';

final _out = Platform.environment['CAPTURE_DIR'];
const _lang = String.fromEnvironment('LANG', defaultValue: 'ar');

void main() {
  setUpAll(() async {
    WidgetController.hitTestWarningShouldBeFatal = true;
    await initializeDateFormatting();
    autoUpdateGoldenFiles = _out != null;
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
    for (final e in find.byType(Image).evaluate()) {
      await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
    }
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<(AppStore, NavigatorState)> boot(
    WidgetTester tester, {
    bool signedIn = true,
    PendingBackend pending = const AwaitingBackend(),
    void Function(FakeApi api)? setup,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FakeApi()
      ..bookings.add(FakeApi.booking('6-1', status: 'confirmed'))
      ..bookings.add(FakeApi.booking('6-2', day: 4))
      ..bookings.add(
        FakeApi.booking(
          '6-3',
          status: 'completed',
          day: -3,
          canCancel: false,
          canReschedule: false,
        ),
      )
      ..loyaltyEnabled = true;
    setup?.call(api);
    final storage = MemoryStorage();
    if (signedIn) {
      storage.values[StorageKeys.accessToken] = api.access;
      storage.values[StorageKeys.refreshToken] = api.refresh;
      storage.values[StorageKeys.lastLinkId] = '6';
    }
    final store = AppStore(fakeServices(api, storage), pending: pending);
    await tester.pumpWidget(
      SrbApp(
        store: store,
        settings: AppSettings(isArabic: _lang == 'ar'),
      ),
    );
    await settle(tester);
    return (store, tester.state<NavigatorState>(find.byType(Navigator).first));
  }

  final cases = <String, Future<void> Function(WidgetTester)>{
    'phone': (t) => boot(t, signedIn: false),
    'otp': (t) async {
      final (store, nav) = await boot(t, signedIn: false);
      await t.runAsync(() => store.sendOtp('0500000001'));
      nav.pushNamed(AppRoutes.otp);
    },
    'home': (t) => boot(t),
    'pkgs': (t) async => (await boot(t)).$1.setTab(AppTab.packages),
    'shop': (t) async =>
        (await boot(t)).$1
            .openTab(AppTab.packages, packages: PackagesSegment.shop),
    'unlinked': (t) async {
      final (_, nav) = await boot(t, signedIn: true);
      unawaited(nav.pushNamed(AppRoutes.unlinked));
    },
    'activate': (t) async {
      final (_, nav) = await boot(t, signedIn: true);
      unawaited(nav.pushNamed(AppRoutes.activate));
    },
    'scan': (t) async {
      final (_, nav) = await boot(t, signedIn: true);
      unawaited(nav.pushNamed(AppRoutes.scan));
    },
    'linked': (t) async {
      final (_, nav) = await boot(t, signedIn: true);
      unawaited(nav.pushNamed(AppRoutes.linked, arguments: 6));
    },
    'pick': (t) async {
      final (_, nav) = await boot(t, signedIn: true);
      unawaited(nav.pushNamed(AppRoutes.pickSalon));
    },
    'denied': (t) async {
      final (_, nav) = await boot(t, signedIn: true);
      unawaited(nav.pushNamed(AppRoutes.accessDenied));
    },
    'edit': (t) async {
      final (_, nav) = await boot(t, signedIn: true);
      unawaited(nav.pushNamed(AppRoutes.editProfile));
    },
    'phone_change': (t) async {
      final (_, nav) = await boot(t, signedIn: true);
      unawaited(nav.pushNamed(AppRoutes.changePhone));
    },
    'sh_dev_tools': (t) async {
      final (_, nav) = await boot(t);
      showDevToolsSheet(nav.context);
    },
    'sh_contact': (t) async {
      final (_, nav) = await boot(t);
      showContactSalonSheet(nav.context);
    },
    'sh_logout': (t) async {
      final (_, nav) = await boot(t);
      showLogoutSheet(nav.context);
    },
    'sh_switch': (t) async {
      final (_, nav) = await boot(t);
      showSwitchSalonSheet(nav.context);
    },
    'sh_pkg': (t) async {
      final (_, nav) = await boot(t);
      showPackageDetailsSheet(nav.context, '6-9');
    },
    'offline': (t) async => (await boot(t)).$1.setOffline(true),
    'past': (t) async =>
        (await boot(t)).$1
            .openTab(AppTab.bookings, bookings: BookingsSegment.past),
    'buy2': (t) async {
      final (_, nav) = await boot(t);
      unawaited(nav.pushNamed(AppRoutes.buyFlow, arguments: 1));
      await settle(t);
      for (final text
          in _lang == 'ar'
              ? ['الدفع الآن', 'متابعة للدفع']
              : ['Pay now', 'Continue to payment']) {
        await t.tap(find.text(text));
        await settle(t);
      }
    },
    'flow4': (t) async {
      final (_, nav) = await boot(t);
      unawaited(nav.pushNamed(AppRoutes.bookingFlow));
      await settle(t);
      final next = _lang == 'ar' ? 'التالي' : 'Next';
      for (final text in [
        'Haircut',
        next,
        next,
        _lang == 'ar' ? 'غدًا' : 'Tomorrow',
        '12:30',
        next,
      ]) {
        await Scrollable.ensureVisible(
          t.element(find.text(text).last),
          alignment: 0.5,
        );
        await t.pump(const Duration(milliseconds: 100));
        await t.tap(find.text(text).last);
        await settle(t);
      }
    },
    'buy': (t) async {
      unawaited((await boot(t)).$2.pushNamed(AppRoutes.buyFlow, arguments: 1));
    },
    'points': (t) async {
      unawaited((await boot(t)).$2.pushNamed(AppRoutes.loyalty, arguments: 6));
    },
    'sh_rate': (t) async {
      showRateVisitSheet((await boot(t)).$2.context, '6-3', stars: 4);
    },
    'sh_rated': (t) async {
      final (store, nav) = await boot(t);
      await t.runAsync(
        () => store.submitRating(
          '6-3',
          const RatingRequest(stars: 4, comment: 'خدمة ممتازة'),
        ),
      );
      showBookingDetailsSheet(nav.context, '6-3');
    },
    'sh_unrated': (t) async {
      showBookingDetailsSheet((await boot(t)).$2.context, '6-3');
    },
    'pkg_pending': (t) async {
      final store = (await boot(t)).$1;
      await t.runAsync(() => store.requestPackage(1, PaymentMethod.salon));
      store.openTab(AppTab.packages, packages: PackagesSegment.mine);
    },
    'pkg_confirmed': (t) async {
      final store = (await boot(
        t,
        setup: (api) => api
          ..bookings[0] = FakeApi.booking(
            '6-1',
            status: 'confirmed',
            package: {'id': '6-9', 'name': 'Hair Ten', 'remaining_sessions': 7},
          )
          ..extraPackages.add({
            'id': 'req-19',
            'link_id': 6,
            'salon_name': 'Rukn Salon',
            'name': 'باقة اليوم الوطني',
            'kind': 'visit',
            'status': 'confirmed',
            'purchased_at': '2026-12-20',
            'expires_at': null,
            'total_sessions': 1,
            'remaining_sessions': 1,
            'items': <Object>[],
            'request_id': 19,
            'fulfillment': 'at_salon',
            'next_booking': null,
          })
          ..nextPackageBooking = {
            'ref': '6-1',
            'date': FakeApi.date(2),
            'start_time': '12:30',
          },
      )).$1;
      store.openTab(AppTab.packages, packages: PackagesSegment.mine);
    },
    'bks_pkg': (t) async {
      final store = (await boot(
        t,
        setup: (api) => api.bookings[0] = FakeApi.booking(
          '6-1',
          status: 'confirmed',
          package: {'id': '6-9', 'name': 'Hair Ten', 'remaining_sessions': 7},
        ),
      )).$1;
      store.setTab(AppTab.bookings);
    },
    'notifs': (t) async {
      final (_, nav) = await boot(
        t,
        setup: (api) => api.notifications.addAll([
          FakeApi.notification(8, 'booking_confirmed', '6-1'),
          FakeApi.notification(7, 'package_confirmed', 'req-19', read: true),
        ]),
      );
      unawaited(nav.pushNamed(AppRoutes.notifications));
    },
    'home_bell': (t) async {
      await boot(
        t,
        setup: (api) => api.notifications.add(
          FakeApi.notification(8, 'booking_confirmed', '6-1'),
        ),
      );
    },
    'bks': (t) async => (await boot(t)).$1.setTab(AppTab.bookings),
    'acc': (t) async => (await boot(t)).$1.setTab(AppTab.account),
    'flow1': (t) async {
      unawaited((await boot(t)).$2.pushNamed(AppRoutes.bookingFlow));
    },
    'flow3': (t) async {
      unawaited(
        (await boot(t)).$2.pushNamed(
          AppRoutes.bookingFlow,
          arguments: const BookingFlowArgs(rescheduleRef: '6-1'),
        ),
      );
    },
    'sh_bk': (t) async {
      showBookingDetailsSheet((await boot(t)).$2.context, '6-2');
    },
    'sh_cancel': (t) async {
      showCancelBookingSheet((await boot(t)).$2.context, '6-2');
    },
  };

  for (final entry in cases.entries) {
    testWidgets('capture ${entry.key}', (tester) async {
      debugDisableShadows = false;
      try {
        await entry.value(tester);
        await settle(tester);
        await expectLater(
          find.byType(SrbApp),
          matchesGoldenFile(Uri.file('$_out/${entry.key}_$_lang.png')),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 4));
      } finally {
        debugDisableShadows = true;
      }
    }, skip: _out == null);
  }
}
