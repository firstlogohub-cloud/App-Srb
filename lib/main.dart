import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/data/app_services.dart';
import 'core/data/app_store.dart';
import 'core/push/firebase_push_messaging.dart';
import 'core/state/app_settings.dart';
import 'core/state/language_sync.dart';
import 'core/storage/secure_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  const storage = SecureStorageService();

  final (push, info) = await (
    FirebasePushMessaging.start(),
    PackageInfo.fromPlatform(),
  ).wait;
  final language = await storage.read(StorageKeys.language);
  final settings = AppSettings(isArabic: language != 'en');
  final store = AppStore(
    AppServices.create(
      config: AppConfig.fromEnvironment(),
      storage: storage,
      languageCode: () => settings.languageCode,
      push: push,
      appVersion: info.version,
    ),
  );
  bindLanguage(store, settings, storage, chosen: language != null);
  runApp(SrbApp(store: store, settings: settings));
}
