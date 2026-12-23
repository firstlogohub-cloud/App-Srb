import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:srb_customer_app/app.dart';
import 'package:srb_customer_app/core/config/app_config.dart';
import 'package:srb_customer_app/core/data/app_services.dart';
import 'package:srb_customer_app/core/data/app_store.dart';
import 'package:srb_customer_app/core/state/app_settings.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';
import 'package:srb_customer_app/features/auth/screens/otp_screen.dart';
import 'package:srb_customer_app/features/shell/screens/app_shell_screen.dart';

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

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  FakeApi devApi() => FakeApi()
    ..overrides['POST auth/otp/request'] = (_) => {
      'expires_in': 300,
      'resend_after': 60,
      'dev_code': '123456',
    };

  Future<AppStore> boot(
    WidgetTester tester,
    FakeApi api,
    AppConfig config,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore(
      AppServices.create(
        config: config,
        storage: MemoryStorage(),
        languageCode: () => 'en',
        adapter: api,
      ),
    );
    await tester.pumpWidget(
      SrbApp(store: store, settings: AppSettings(isArabic: false)),
    );
    await settle(tester);
    await tester.enterText(find.byType(TextField), '0500000001');
    await tapText(tester, 'Send verification code');
    return store;
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  }

  const staging = AppConfig(
    environment: AppEnvironment.staging,
    baseUrl: 'https://staging.test/api/customer/v1/',
  );

  testWidgets('staging fills the dev code and verifies with the server', (
    tester,
  ) async {
    final api = devApi();
    final store = await boot(tester, api, staging);
    expect(find.byType(OtpScreen), findsOneWidget);
    expect(store.devOtpCode, '123456');
    expect(api.calls('POST auth/otp/verify'), isEmpty);
    await tapText(tester, 'Verify and continue');
    expect(api.calls('POST auth/otp/verify').single.data, {
      'country_code': '+966',
      'phone': '0500000001',
      'code': '123456',
    });
    await tapText(tester, 'Rukn Salon');
    expect(find.byType(AppShellScreen), findsOneWidget);
    await finish(tester);
  });

  testWidgets('production ignores a dev code', (tester) async {
    final api = devApi();
    final store = await boot(tester, api, testConfig);
    expect(find.byType(OtpScreen), findsOneWidget);
    expect(store.otpTicket?.devCode, '123456');
    expect(store.devOtpCode, isNull);
    expect(find.text('1'), findsNothing);
    expect(api.calls('POST auth/otp/verify'), isEmpty);
    await finish(tester);
  });

  testWidgets('a malformed dev code is ignored without failing', (
    tester,
  ) async {
    final api = FakeApi()
      ..overrides['POST auth/otp/request'] = (_) => {
        'expires_in': 300,
        'resend_after': 60,
        'dev_code': 12,
      };
    final store = await boot(tester, api, staging);
    expect(find.byType(OtpScreen), findsOneWidget);
    expect(store.devOtpCode, isNull);
    await finish(tester);
  });
}
