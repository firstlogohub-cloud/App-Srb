import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:srb_customer_app/features/shell/widgets/header_bell_button.dart';
import 'package:srb_customer_app/app.dart';
import 'package:srb_customer_app/common/widgets/app_toggle.dart';
import 'package:srb_customer_app/core/config/dev_tools_config.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';
import 'package:srb_customer_app/core/l10n/app_strings.dart';
import 'package:srb_customer_app/features/bookings/state/booking_flow_cubit.dart';
import 'package:srb_customer_app/core/pending/pending_backend.dart';
import 'package:srb_customer_app/core/state/app_settings.dart';
import 'package:srb_customer_app/features/auth/screens/phone_screen.dart';
import 'package:srb_customer_app/features/auth/widgets/phone_field.dart';
import 'package:srb_customer_app/features/auth/widgets/salon_choice_tile.dart';
import 'package:srb_customer_app/features/bookings/screens/booking_flow_screen.dart';
import 'package:srb_customer_app/features/shell/screens/app_shell_screen.dart';

import 'package:srb_customer_app/routing/app_routes.dart';

import 'support/fake_api.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<AppStore> boot(
    WidgetTester tester,
    FakeApi api, {
    bool arabic = false,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore(fakeServices(api));
    await tester.pumpWidget(
      SrbApp(
        store: store,
        settings: AppSettings(isArabic: arabic),
      ),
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

  Future<void> requestCode(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), '0500000001');
    await tapText(tester, 'Send verification code');
  }

  Future<void> signIn(WidgetTester tester) async {
    await requestCode(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);
    final salons = find.byType(SalonChoiceTile);
    if (salons.evaluate().length == 1) {
      await tester.tap(salons);
      await settle(tester);
    }
  }

  Future<void> openCityMenu(WidgetTester tester) async {
    final menu = find.byType(DropdownButton<String>).last;
    await tester.ensureVisible(menu);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(menu);
    await settle(tester);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  }

  Future<void> reachReview(WidgetTester tester) async {
    await tapText(tester, 'Book an appointment');
    await tapText(tester, 'Haircut');
    expect(find.text('Uses package'), findsOneWidget);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Tomorrow');
    await tapText(tester, '12:30');
    await tapText(tester, 'Next');
    expect(find.text('Review and confirm'), findsWidgets);
  }

  testWidgets('boots to the Arabic phone screen', (tester) async {
    await boot(tester, FakeApi(), arabic: true);
    expect(find.text('أهلًا بك في سرب'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('phone validation and unregistered numbers', (tester) async {
    final api = FakeApi();
    api.overrides['POST auth/otp/request'] = (_) =>
        FakeResponse.error(404, 'not_registered', 'Not registered.');
    await boot(tester, api);
    await tapText(tester, 'Send verification code');
    expect(find.text('Enter your mobile number first'), findsOneWidget);
    await requestCode(tester);
    expect(
      find.text('Your number isn’t linked to any salon on SRB'),
      findsOneWidget,
    );
    await tapText(tester, 'I have an activation code');
    await tapText(tester, 'Activate');
    expect(find.text('Enter the full 6-digit code'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '482915');
    await tapText(tester, 'Activate');
    expect(find.textContaining('This isn’t available'), findsOneWidget);
    expect(find.text('Your account is linked'), findsNothing);
    await tapText(tester, 'Scan QR code');
    await tapText(tester, 'Scan the code');
    expect(find.textContaining('This isn’t available'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back').first);
    await settle(tester);
    await tapText(tester, 'Edit number');
    expect(find.byType(PhoneScreen), findsOneWidget);
    await finish(tester);
  });

  testWidgets('wrong code shows the server message', (tester) async {
    await boot(tester, FakeApi());
    await requestCode(tester);
    await tester.enterText(find.byType(TextField), '999999');
    await settle(tester);
    expect(find.text('Incorrect code. Attempts left: 4'), findsOneWidget);
    expect(find.text('Resend code'), findsNothing);
    await finish(tester);
  });

  testWidgets('home, packages, offers and account show API data', (
    tester,
  ) async {
    final api = FakeApi()
      ..bookings.add(FakeApi.booking('6-1', status: 'confirmed'))
      ..bookings.add(FakeApi.booking('6-2', status: 'completed', day: -3));
    await boot(tester, api);
    await signIn(tester);
    expect(find.byType(AppShellScreen), findsOneWidget);
    expect(find.text('Rukn Salon'), findsWidgets);
    expect(find.text('Your next appointment'), findsOneWidget);
    expect(find.textContaining('No end date'), findsOneWidget);
    await tapText(tester, 'Packages');
    expect(find.text('7 of 10 left'), findsOneWidget);
    await tapText(tester, 'Details');
    expect(find.text('SAR 250'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await settle(tester);
    await tapText(tester, 'Salon packages');
    expect(find.text('Groom Package'), findsOneWidget);
    expect(find.text('Save 25%'), findsOneWidget);
    await tapText(tester, 'Yearly');
    expect(find.text('Groom Package'), findsNothing);
    await tapText(tester, 'All');
    await tapText(tester, 'Choose package');
    await finish(tester);
  });

  testWidgets('booking sends one request and shows pending', (tester) async {
    final api = FakeApi();
    await boot(tester, api);
    await signIn(tester);
    await reachReview(tester);
    expect(find.text('SAR 21.74'), findsWidgets);
    expect(find.textContaining('Package use isn’t sent'), findsOneWidget);
    await tester.tap(find.text('Confirm booking'));
    await tester.tap(find.text('Confirm booking'), warnIfMissed: false);
    await settle(tester);
    expect(find.text('Booking request sent'), findsOneWidget);
    final calls = api.calls('POST branches/6/bookings');
    expect(calls.length, 1);
    expect(calls.single.data, {
      'service_ids': [34],
      'date': FakeApi.date(1),
      'start': '12:30',
    });
    expect(calls.single.headers['Idempotency-Key'], hasLength(36));
    await tapText(tester, 'View my bookings');
    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Awaiting confirmation'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('retry after a lost connection reuses the key', (tester) async {
    final api = FakeApi();
    await boot(tester, api);
    await signIn(tester);
    await reachReview(tester);
    api.overrides['POST branches/6/bookings'] = (r) =>
        throw DioException.connectionError(requestOptions: r, reason: 'off');
    await tapText(tester, 'Confirm booking');
    expect(find.textContaining('kept as pending'), findsOneWidget);
    api.overrides.clear();
    await tapText(tester, 'Confirm booking');
    expect(find.text('Booking request sent'), findsOneWidget);
    final keys = api
        .calls('POST branches/6/bookings')
        .map((r) => r.headers['Idempotency-Key'])
        .toSet();
    expect(keys.length, 1);
    await finish(tester);
  });

  Future<void> loseResponse(
    WidgetTester tester,
    FakeApi api, {
    required bool stored,
  }) async {
    api.overrides['POST branches/6/bookings'] = (r) {
      if (stored) {
        api.bookings.add(
          FakeApi.booking('6-90', day: 1)
            ..['idempotency'] = r.headers['Idempotency-Key'],
        );
      }
      throw DioException.receiveTimeout(
        timeout: const Duration(seconds: 1),
        requestOptions: r,
      );
    };
    await tapText(tester, 'Confirm booking');
    expect(find.textContaining('kept as pending'), findsOneWidget);
    api.overrides['POST branches/6/bookings'] = (r) {
      final key = r.headers['Idempotency-Key'];
      final old = api.bookings.where((b) => b['idempotency'] == key);
      if (old.isNotEmpty) return FakeResponse(201, old.first);
      final data = r.data as Map;
      final created = FakeApi.booking('6-91')
        ..['date'] = data['date']
        ..['start_time'] = data['start']
        ..['idempotency'] = key;
      api.bookings.add(created);
      return FakeResponse(201, created);
    };
  }

  Future<void> close(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Close').first);
    await settle(tester);
  }

  testWidgets('closing after a timeout and booking again never duplicates', (
    tester,
  ) async {
    final api = FakeApi();
    await boot(tester, api);
    await signIn(tester);
    await reachReview(tester);
    await loseResponse(tester, api, stored: true);
    await close(tester);
    await reachReview(tester);
    await tapText(tester, 'Confirm booking');
    expect(find.text('Booking request sent'), findsOneWidget);
    expect(api.bookings.length, 1);
    await finish(tester);
  });

  testWidgets('a different booking after a timeout warns first', (
    tester,
  ) async {
    final api = FakeApi();
    await boot(tester, api);
    await signIn(tester);
    await reachReview(tester);
    await loseResponse(tester, api, stored: true);
    await tester.tap(find.bySemanticsLabel('Back').first);
    await settle(tester);
    await tapText(tester, '6:00');
    await tapText(tester, 'Next');
    await tapText(tester, 'Confirm booking');
    expect(find.textContaining('earlier request reached'), findsOneWidget);
    expect(api.bookings.length, 1);
    await tapText(tester, 'Confirm booking');
    expect(find.text('Booking request sent'), findsOneWidget);
    expect(api.bookings.length, 2);
    await finish(tester);
  });

  testWidgets('a lost request survives an app restart', (tester) async {
    final api = FakeApi();
    final storage = MemoryStorage();
    Future<void> start() async {
      await tester.pumpWidget(
        SrbApp(
          key: UniqueKey(),
          store: AppStore(fakeServices(api, storage)),
          settings: AppSettings(isArabic: false),
        ),
      );
      await settle(tester);
    }

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await start();
    await signIn(tester);
    await reachReview(tester);
    await loseResponse(tester, api, stored: true);
    await start();
    await reachReview(tester);
    await tapText(tester, 'Confirm booking');
    expect(find.text('Booking request sent'), findsOneWidget);
    expect(api.bookings.length, 1);
    expect(
      storage.values.keys.where((k) => k.startsWith('booking_attempt')),
      isEmpty,
    );
    await finish(tester);
  });

  testWidgets('a cancelled replay is shown and never books again', (
    tester,
  ) async {
    final api = FakeApi();
    await boot(tester, api);
    await signIn(tester);
    await reachReview(tester);
    await loseResponse(tester, api, stored: true);
    api.bookings.single['status'] = 'cancelled';
    await tapText(tester, 'Confirm booking');
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Booking request sent'), findsNothing);
    expect(api.bookings.length, 1);
    final keys = api
        .calls('POST branches/6/bookings')
        .map((r) => r.headers['Idempotency-Key'])
        .toSet();
    expect(keys.length, 1);
    await finish(tester);
  });

  testWidgets('the day strip offers today to day 60', (tester) async {
    final api = FakeApi()..bookings.add(FakeApi.booking('6-1', day: 40));
    final store = await boot(tester, api);
    await signIn(tester);
    AppStrings strings() => const AppStrings(false);
    final fresh = BookingFlowCubit.create(store, strings);
    expect(fresh.maxDay, 60);
    final later = BookingFlowCubit.reschedule(
      store,
      strings,
      store.booking('6-1')!,
    );
    expect(later.maxDay, 60);
    expect(later.state.day, 40);
    unawaited(fresh.close());
    unawaited(later.close());
    await finish(tester);
  });

  testWidgets('only a confirmed status shows as confirmed', (tester) async {
    for (final (status, text) in const [
      ('confirmed', 'Your booking is confirmed'),
      ('rejected', 'Declined'),
    ]) {
      final api = FakeApi();
      api.overrides['POST branches/6/bookings'] = (_) =>
          FakeResponse(201, FakeApi.booking('6-7', status: status));
      await boot(tester, api);
      await signIn(tester);
      await reachReview(tester);
      await tapText(tester, 'Confirm booking');
      expect(find.text(text), findsWidgets);
      await finish(tester);
    }
  });

  testWidgets('lost cancel and reschedule answers are checked', (tester) async {
    final api = FakeApi()..bookings.add(FakeApi.booking('6-1'));
    final store = await boot(tester, api);
    await signIn(tester);
    Never lose(RequestOptions r) => throw DioException.receiveTimeout(
      timeout: const Duration(seconds: 1),
      requestOptions: r,
    );
    api.overrides['POST bookings/6-1/reschedule'] = (r) {
      api.bookings.single['start_time'] = '18:00';
      lose(r);
    };
    await tapText(tester, 'Bookings');
    await tapText(tester, '12:30 PM');
    await tapText(tester, 'Reschedule');
    await tapText(tester, '6:00');
    await tapText(tester, 'Next');
    await tapText(tester, 'Confirm new time');
    expect(find.text('New time requested'), findsOneWidget);
    await tapText(tester, 'View my bookings');
    api.overrides['POST bookings/6-1/cancel'] = lose;
    await tapText(tester, '6:00 PM');
    await tapText(tester, 'Cancel booking');
    await tapText(tester, 'Yes, cancel it');
    expect(
      find.text('The server took too long. Please try again.'),
      findsOneWidget,
    );
    expect(store.upcomingBookings().length, 1);
    api.overrides['POST bookings/6-1/cancel'] = (r) {
      api.bookings.single['status'] = 'cancelled';
      lose(r);
    };
    await tapText(tester, 'Yes, cancel it');
    expect(store.upcomingBookings(), isEmpty);
    await finish(tester);
  });

  testWidgets('a taken slot returns to time selection with a new key', (
    tester,
  ) async {
    final api = FakeApi();
    await boot(tester, api);
    await signIn(tester);
    await reachReview(tester);
    api.overrides['POST branches/6/bookings'] = (_) =>
        FakeResponse.error(409, 'slot_unavailable');
    await tapText(tester, 'Confirm booking');
    expect(find.textContaining('just taken'), findsOneWidget);
    api.overrides.clear();
    await tapText(tester, '6:00');
    await tapText(tester, 'Next');
    await tapText(tester, 'Confirm booking');
    expect(find.text('Booking request sent'), findsOneWidget);
    final keys = api
        .calls('POST branches/6/bookings')
        .map((r) => r.headers['Idempotency-Key'])
        .toSet();
    expect(keys.length, 2);
    await finish(tester);
  });

  testWidgets('late cancellation warns, then cancels', (tester) async {
    final api = FakeApi()..bookings.add(FakeApi.booking('6-1'));
    await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Bookings');
    await tapText(tester, '12:30 PM');
    await tapText(tester, 'Cancel booking');
    expect(find.textContaining('Late cancellation'), findsOneWidget);
    await tapText(tester, 'Yes, cancel it');
    expect(find.textContaining('late cancellation'), findsOneWidget);
    expect(api.calls('POST bookings/6-1/cancel').length, 1);
    await tapText(tester, 'Bookings');
    expect(find.text('Past (1)'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a failed cancellation keeps the booking', (tester) async {
    final api = FakeApi()..bookings.add(FakeApi.booking('6-1'));
    api.overrides['POST bookings/6-1/cancel'] = (_) =>
        FakeResponse.error(409, 'cancel_not_allowed', 'Not allowed.');
    final store = await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Bookings');
    await tapText(tester, '12:30 PM');
    await tapText(tester, 'Cancel booking');
    await tapText(tester, 'Yes, cancel it');
    expect(find.text('Not allowed.'), findsOneWidget);
    expect(store.upcomingBookings().length, 1);
    await finish(tester);
  });

  testWidgets('buttons follow the server permissions', (tester) async {
    final api = FakeApi()
      ..bookings.add(FakeApi.booking('6-1', canReschedule: false));
    await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Bookings');
    await tapText(tester, '12:30 PM');
    expect(find.text('Cancel booking'), findsOneWidget);
    await tapText(tester, 'Reschedule');
    expect(find.textContaining('can’t be rescheduled'), findsOneWidget);
    expect(find.byType(BookingFlowScreen), findsNothing);
    await finish(tester);
  });

  testWidgets('reschedules a booking', (tester) async {
    final api = FakeApi()..bookings.add(FakeApi.booking('6-1'));
    await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Bookings');
    await tapText(tester, '12:30 PM');
    await tapText(tester, 'Reschedule');
    expect(find.byType(BookingFlowScreen), findsOneWidget);
    await tapText(tester, '6:00');
    await tapText(tester, 'Next');
    await tapText(tester, 'Confirm new time');
    expect(find.text('New time requested'), findsOneWidget);
    expect(api.calls('POST bookings/6-1/reschedule').single.data, {
      'date': FakeApi.date(2),
      'start': '18:00',
      'employee_id': 3,
    });
    await finish(tester);
  });

  testWidgets('load failure can be retried', (tester) async {
    final api = FakeApi();
    for (final path in const [
      'branches/6',
      'branches/6/services',
      'branches/6/employees',
      'branches/6/packages',
      'bookings',
      'my-packages',
    ]) {
      api.overrides['GET $path'] = (_) =>
          FakeResponse.error(500, 'server_error', 'Server down.');
    }
    await boot(tester, api);
    await signIn(tester);
    expect(find.text('Server down.'), findsOneWidget);
    api.overrides.clear();
    await tapText(tester, 'Try again');
    expect(find.text('Book an appointment'), findsOneWidget);
    await finish(tester);
  });

  for (final arabic in const [true, false]) {
    final lang = arabic ? 'Arabic' : 'English';

    testWidgets('$lang: failed services leave the rest usable', (tester) async {
      final api = FakeApi();
      api.overrides['GET branches/6/services'] = (_) =>
          FakeResponse.error(500, 'server_error', 'Server down.');
      final store = await boot(tester, api, arabic: arabic);
      final t = AppStrings(arabic);
      await tester.enterText(find.byType(TextField), '0500000001');
      await tapText(tester, t.sendOtp);
      await tester.enterText(find.byType(TextField), '123456');
      await settle(tester);
      await tapText(tester, 'Rukn Salon');
      expect(find.byType(AppShellScreen), findsOneWidget);
      expect(find.text('Server down.'), findsNothing);
      expect(store.catalog!.staff, isNotEmpty);
      await tapText(tester, t.bookNow);
      expect(find.byType(BookingFlowScreen), findsNothing);
      expect(find.text(t.loadErrT), findsOneWidget);
      api.overrides.clear();
      unawaited(store.refresh());
      await settle(tester);
      await tapText(tester, t.bookNow);
      expect(find.byType(BookingFlowScreen), findsOneWidget);
      await finish(tester);
    });

    testWidgets('$lang: failed packages are not shown as empty', (
      tester,
    ) async {
      final api = FakeApi();
      api.overrides['GET branches/6/packages'] = (_) =>
          FakeResponse.error(500, 'server_error', 'Server down.');
      final store = await boot(tester, api, arabic: arabic);
      final t = AppStrings(arabic);
      await tester.enterText(find.byType(TextField), '0500000001');
      await tapText(tester, t.sendOtp);
      await tester.enterText(find.byType(TextField), '123456');
      await settle(tester);
      await tapText(tester, 'Rukn Salon');
      store.openTab(AppTab.packages, packages: PackagesSegment.shop);
      await settle(tester);
      expect(find.text('Server down.'), findsOneWidget);
      expect(find.text(t.noPlans), findsNothing);
      await finish(tester);
    });

    testWidgets('$lang: an unknown booking status is explained', (
      tester,
    ) async {
      final api = FakeApi();
      api.overrides['POST branches/6/bookings'] = (r) {
        final held = FakeApi.booking('6-77', status: 'on_hold');
        api.bookings.add(held);
        return FakeResponse(201, held);
      };
      final store = await boot(tester, api, arabic: arabic);
      final t = AppStrings(arabic);
      await tester.enterText(find.byType(TextField), '0500000001');
      await tapText(tester, t.sendOtp);
      await tester.enterText(find.byType(TextField), '123456');
      await settle(tester);
      await tapText(tester, 'Rukn Salon');
      await tapText(tester, t.bookNow);
      await tapText(tester, 'Haircut');
      await tapText(tester, t.next);
      await tapText(tester, t.next);
      await tapText(tester, t.tomorrow);
      await tapText(tester, '12:30');
      await tapText(tester, t.next);
      await tapText(tester, t.confirm);
      expect(find.text(t.statusUnknownNote), findsOneWidget);
      expect(find.text(t.bookedT), findsNothing);
      expect(api.calls('POST branches/6/bookings'), hasLength(1));
      expect(store.upcomingBookings().single.ref, '6-77');
      await finish(tester);
    });

    testWidgets('$lang: an unconfirmed sign out says so', (tester) async {
      final api = FakeApi();
      final store = await boot(tester, api, arabic: arabic);
      final t = AppStrings(arabic);
      await tester.enterText(find.byType(TextField), '0500000001');
      await tapText(tester, t.sendOtp);
      await tester.enterText(find.byType(TextField), '123456');
      await settle(tester);
      await tapText(tester, 'Rukn Salon');
      api.overrides['POST auth/logout'] = (_) =>
          FakeResponse.error(500, 'server_error');
      store.openTab(AppTab.account);
      await settle(tester);
      await tapText(tester, t.signOut);
      await tapText(tester, t.signOut);
      expect(find.byType(PhoneScreen), findsOneWidget);
      expect(find.text(t.signOutUnconfirmed), findsOneWidget);
      await finish(tester);
    });
  }

  testWidgets('an expired session returns to sign in', (tester) async {
    final api = FakeApi();
    final store = await boot(tester, api);
    await signIn(tester);
    api
      ..access = 'other'
      ..refresh = 'other';
    final refreshed = store.refresh();
    await settle(tester);
    await refreshed;
    expect(find.byType(PhoneScreen), findsOneWidget);
    expect(store.customer, isNull);
    await finish(tester);
  });

  testWidgets('no active salon, then one appears', (tester) async {
    final api = FakeApi();
    api.overrides['POST auth/otp/verify'] = (_) => {
      'access': api.access,
      'refresh': api.refresh,
      'customer': api.profile,
      'branches': <Object>[],
    };
    await boot(tester, api);
    await signIn(tester);
    expect(find.text('I have an activation code'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(find.byType(SalonChoiceTile), findsOneWidget);
    await tapText(tester, 'Rukn Salon');
    expect(find.byType(AppShellScreen), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a single salon is shown before entering', (tester) async {
    final store = await boot(tester, FakeApi());
    await requestCode(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);
    expect(find.text('Hello Mohammed'), findsOneWidget);
    expect(find.byType(SalonChoiceTile), findsOneWidget);
    expect(
      find.text('Your number is linked to this salon. Tap it to continue.'),
      findsOneWidget,
    );
    expect(find.byType(AppShellScreen), findsNothing);
    expect(store.salonId, isNull);
    await tapText(tester, 'Rukn Salon');
    expect(find.byType(AppShellScreen), findsOneWidget);
    final reopened = await tester.runAsync(store.restoreSession);
    expect(reopened, SignInDestination.app);
    await finish(tester);
  });

  testWidgets('several salons can be picked and switched', (tester) async {
    await boot(tester, FakeApi(branchCount: 2));
    await signIn(tester);
    expect(find.text('Hello Mohammed'), findsOneWidget);
    await tapText(tester, 'Seer Salon');
    expect(find.byType(AppShellScreen), findsOneWidget);
    await tapText(tester, 'Seer Salon');
    await tapText(tester, 'Rukn Salon');
    expect(find.text('You’re now at Rukn Salon'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('profile edit, language and sign out', (tester) async {
    final api = FakeApi();
    final store = await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Account');
    await tapText(tester, 'Edit');
    await tester.enterText(find.byType(TextField).first, 'New Name');
    await tapText(tester, 'Save');
    expect(api.calls('PATCH me').single.data, {'name': 'New Name'});
    expect(find.text('New Name'), findsOneWidget);
    await tapText(tester, 'العربية');
    expect(
      Directionality.of(tester.element(find.text('حسابي').first)),
      TextDirection.rtl,
    );
    await tapText(tester, 'تسجيل الخروج');
    await tapText(tester, 'تسجيل الخروج');
    expect(find.byType(PhoneScreen), findsOneWidget);
    expect(store.customer, isNull);
    await finish(tester);
  });

  testWidgets('profile, reminders and contact keep their full UI', (
    tester,
  ) async {
    final api = FakeApi();
    await boot(tester, api);
    await signIn(tester);
    expect(find.text('Opening hours: Not set'), findsOneWidget);
    await tapText(tester, 'Account');
    expect(find.text('WhatsApp reminders'), findsOneWidget);
    await tester.tap(find.byType(AppToggle).first);
    await settle(tester);
    expect(api.calls('PATCH me').single.data, {'whatsapp_reminders': false});
    expect(tester.widget<AppToggle>(find.byType(AppToggle).first).value, false);
    await tapText(tester, 'Contact the salon');
    await tapText(tester, 'Call');
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tapText(tester, 'Edit');
    await tester.enterText(find.byType(TextField).at(1), 'bad');
    await tapText(tester, 'Save');
    expect(find.text('That email address isn’t valid'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'a@b.com');
    await openCityMenu(tester);
    await tapText(tester, 'Riyadh');
    await tapText(tester, 'Save');
    expect(api.calls('PATCH me').last.data, {
      'email': 'a@b.com',
      'city': 'riyadh',
    });
    expect(find.text('a@b.com'), findsOneWidget);
    expect(find.text('Riyadh'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('profile fields come from the server and only changes are sent', (
    tester,
  ) async {
    final api = FakeApi()
      ..email = 'm@srb.sa'
      ..city = 'jeddah'
      ..birthDate = '1995-04-12';
    await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Account');
    expect(find.text('m@srb.sa'), findsOneWidget);
    expect(find.text('Jeddah'), findsOneWidget);
    expect(find.text('12 April 1995'), findsOneWidget);
    await tapText(tester, 'Edit');
    expect(find.text('m@srb.sa'), findsOneWidget);
    await tapText(tester, 'Save');
    expect(api.calls('PATCH me'), isEmpty);
    await finish(tester);
  });

  testWidgets('the bell shows unread notifications and opens them', (
    tester,
  ) async {
    final api = FakeApi()
      ..bookings.add(FakeApi.booking('6-1', status: 'confirmed'))
      ..notifications.addAll([
        FakeApi.notification(8, 'booking_confirmed', '6-1'),
        FakeApi.notification(7, 'package_confirmed', 'req-19'),
      ]);
    await boot(tester, api);
    await signIn(tester);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byType(HeaderBellButton));
    await settle(tester);
    expect(find.text('Booking confirmed'), findsOneWidget);
    expect(find.text('Package confirmed'), findsOneWidget);
    expect(api.calls('POST notifications/read').single.data, {'all': true});
    await tapText(tester, 'Booking confirmed');
    expect(find.text('Booking details'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await settle(tester);
    await tapText(tester, 'Package confirmed');
    expect(find.text('My packages'), findsOneWidget);
    expect(find.text('2'), findsNothing);
    await finish(tester);
  });

  testWidgets('a confirmed visit package and package bookings show', (
    tester,
  ) async {
    final api = FakeApi()
      ..bookings.add(
        FakeApi.booking(
          '6-1',
          status: 'confirmed',
          package: {'id': '6-9', 'name': 'Hair Ten', 'remaining_sessions': 7},
        ),
      )
      ..packageRequests.add({
        'id': 19,
        'link_id': 6,
        'salon_name': 'Rukn Salon',
        'package_id': 10,
        'package_name': 'National Day',
        'price': '17.39',
        'payment_method': 'salon',
        'status': 'done',
        'created_at': '2026-12-20T11:55:36',
        'decided_at': '2026-12-20T11:56:00',
        'package_kind': 'visit',
        'fulfillment': 'at_salon',
      })
      ..extraPackages.add({
        'id': 'req-19',
        'link_id': 6,
        'salon_name': 'Rukn Salon',
        'name': 'National Day',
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
      });
    api.extraPackages.add({
      ...api.extraPackages.single,
      'id': '6-11',
      'name': 'Beard Five',
      'kind': 'sessions',
      'status': 'active',
      'request_id': null,
      'next_booking': {
        'ref': '6-1',
        'date': FakeApi.date(2),
        'start_time': '12:30',
      },
    });
    await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Bookings');
    expect(find.textContaining('From package: 1 visit'), findsOneWidget);
    await tapText(tester, 'Packages');
    expect(find.text('National Day'), findsOneWidget);
    expect(
      find.text('Order no. 19 · Used at the cashier on your visit'),
      findsOneWidget,
    );
    expect(find.text('Next visit from this package'), findsOneWidget);
    await tapText(tester, 'Next visit from this package');
    expect(find.text('Booking details'), findsOneWidget);
    expect(find.text('From package'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('country, birth date, number change and notifications', (
    tester,
  ) async {
    final api = FakeApi();
    await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Account');
    expect(find.text('Saudi Arabia'), findsOneWidget);
    expect(find.text('Date of birth'), findsOneWidget);
    await tester.ensureVisible(find.byType(AppToggle).last);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byType(AppToggle).last);
    await settle(tester);
    expect(api.calls('PATCH me').single.data, {'notifications_enabled': false});
    await tapText(tester, 'Edit');
    expect(find.text('Saudi Arabia'), findsWidgets);
    await openCityMenu(tester);
    await tapText(tester, 'Jeddah');
    expect(find.text('Choose a city'), findsNothing);
    await tapText(tester, 'Choose your date of birth');
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tapText(tester, 'OK');
    expect(find.text('Choose your date of birth'), findsNothing);
    await tapText(tester, 'Change number');
    await tapText(tester, 'Send code');
    expect(find.text('Enter your mobile number first'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0500000001');
    await tapText(tester, 'Send code');
    expect(find.text('This is already your number'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0551234567');
    await tapText(tester, 'Send code');
    expect(api.calls('POST me/phone/request').single.data, {
      'country_code': '+966',
      'phone': '0551234567',
    });
    await tester.enterText(find.byType(TextField).last, '123456');
    await settle(tester);
    await tapText(tester, 'Confirm new number');
    expect(api.calls('POST me/phone/verify').single.data, {
      'country_code': '+966',
      'phone': '0551234567',
      'code': '123456',
    });
    expect(find.text('Your mobile number was changed'), findsOneWidget);
    expect(api.phone, '966551234567');
    await finish(tester);
  });

  testWidgets('developer tools are hidden without the development flag', (
    tester,
  ) async {
    final store = await boot(tester, FakeApi());
    expect(find.text('Developer tools'), findsNothing);
    store.setOffline(true);
    expect(store.offline, isFalse);
    await signIn(tester);
    await tapText(tester, 'Account');
    expect(find.text('Developer tools'), findsNothing);
    await finish(tester);
  }, skip: DevToolsConfig.enabled);

  testWidgets('developer tools simulate offline and an unlinked salon', (
    tester,
  ) async {
    final api = FakeApi();
    final store = await boot(tester, api);
    await signIn(tester);
    await tapText(tester, 'Account');
    await tapText(tester, 'Developer tools');
    await tapText(tester, 'Open a direct link to an unlinked salon');
    await tapText(tester, 'Back to my salon');
    store.setOffline(true);
    final sent = api.requests.length;
    expect((await store.refresh())?.isNetwork, isTrue);
    expect(api.requests.length, sent);
    store.setOffline(false);
    await finish(tester);
  }, skip: !DevToolsConfig.enabled);

  testWidgets('a supported backend reaches the restored success screens', (
    tester,
  ) async {
    final api = FakeApi();
    final store = AppStore(fakeServices(api), pending: _ReadyBackend());
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SrbApp(store: store, settings: AppSettings(isArabic: false)),
    );
    await settle(tester);
    await signIn(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(nav.pushNamed(AppRoutes.activate));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '111111');
    await tapText(tester, 'Activate');
    expect(find.text('Your account is linked'), findsOneWidget);
    await tapText(tester, 'Go to the salon');
    expect(find.byType(AppShellScreen), findsOneWidget);
    await finish(tester);
  });

  testWidgets('the phone field limits digits, not spaces', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PhoneField(
            controller: controller,
            hasError: false,
            onChanged: (_) {},
            onSubmitted: () {},
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '00966 54 275 6336');
    expect(controller.text, '00966 54 275 6336');
    await tester.enterText(find.byType(TextField), '٠٥٤٢٧٥٦٣٣٦');
    expect(controller.text, '0542756336');
    await tester.enterText(find.byType(TextField), '123456789012345678');
    expect(controller.text, '0542756336');
  });
}

class _ReadyBackend extends AwaitingBackend {
  @override
  Future<int> redeemInvitation(String code) async => 6;
}
