import 'dart:async';

import '../data/app_store.dart';
import '../storage/secure_storage_service.dart';
import 'app_settings.dart';

void bindLanguage(
  AppStore store,
  AppSettings settings,
  KeyValueStorage storage, {
  required bool chosen,
}) {
  if (chosen) store.preferredLanguage = settings.languageCode;
  store.onServerLanguage = (language) => settings.setArabic(language == 'ar');
  settings.stream.listen((_) {
    unawaited(
      storage
          .write(StorageKeys.language, settings.languageCode)
          .catchError((Object _) {}),
    );
    unawaited(store.saveLanguage(settings.languageCode));
  });
}
