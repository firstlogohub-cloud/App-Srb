import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../features/account/data/profile_models.dart';
import '../../network/api_exception.dart';
import '../../utils/phone_number.dart';
import 'store_core.dart';
import 'store_types.dart';

mixin ProfileActions on StoreCore {
  String? preferredLanguage;
  bool _syncingLanguage = false;
  void Function(String language)? onServerLanguage;

  ProfileError? validateProfile(String name, String email) {
    if (!isValidName(name)) return ProfileError.name;
    final value = email.trim();
    final valid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
    return value.isEmpty || valid.hasMatch(value) ? null : ProfileError.email;
  }

  bool isValidName(String name) =>
      name.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '').length >= 2;

  bool isCurrentPhone(PhoneNumber number) =>
      PhoneNumber.tryParse('+${customer?.phone ?? ''}')?.stored ==
      number.stored;

  Future<void> requestPhoneChange(PhoneNumber number) => run(
    () => services.profile.requestPhoneChange(
      PhoneChangeRequest(
        countryCode: number.countryCode,
        phone: number.requestPhone,
      ),
    ),
  );

  Future<void> confirmPhoneChange(PhoneNumber number, String code) async {
    final updated = await run(
      () => services.profile.verifyPhoneChange(
        PhoneChangeRequest(
          countryCode: number.countryCode,
          phone: number.requestPhone,
          code: code,
        ),
      ),
    );
    emit(state.copyWith(customer: updated));
  }

  Future<void> setNotifications(bool enabled) =>
      _savePreference(ProfileUpdate(notificationsEnabled: enabled));

  Future<void> setReminders(bool enabled) =>
      _savePreference(ProfileUpdate(whatsappReminders: enabled));

  Future<void> _savePreference(ProfileUpdate update) async {
    final updated = await run(() => services.profile.update(update));
    emit(state.copyWith(customer: updated));
  }

  Future<void> reloadProfile() async {
    try {
      final profile = await run(services.profile.me);
      emit(state.copyWith(customer: profile));
    } on ApiException {
      return;
    }
  }

  Future<void> saveProfile({
    required String name,
    required String email,
    required String city,
    required DateTime? birthDate,
  }) async {
    final current = customer;
    final newName = name.trim();
    final newEmail = email.trim();
    final update = ProfileUpdate(
      name: newName == current?.name ? null : newName,
      email: newEmail == (current?.email ?? '') ? null : newEmail,
      city: city == (current?.city ?? '') ? null : city,
      birthDate: _sameDay(birthDate, current?.birthDate) ? null : birthDate,
    );
    if (update.isEmpty) return;
    final updated = await run(() => services.profile.update(update));
    emit(state.copyWith(customer: updated));
  }

  static bool _sameDay(DateTime? a, DateTime? b) =>
      a == null ||
      (b != null && a.year == b.year && a.month == b.month && a.day == b.day);

  Future<void> saveLanguage(String language) {
    preferredLanguage = language;
    return syncLanguage();
  }

  @protected
  Future<void> syncLanguage() async {
    final current = customer;
    if (current == null || _syncingLanguage) return;
    final wanted = preferredLanguage;
    if (wanted == null) {
      if (current.language == 'ar' || current.language == 'en') {
        onServerLanguage?.call(current.language);
      }
      return;
    }
    if (wanted == current.language) return;
    _syncingLanguage = true;
    final session = sessionId;
    var sent = wanted;
    try {
      while (true) {
        final updated = await run(
          () => services.profile.update(ProfileUpdate(language: sent)),
        );
        emit(state.copyWith(customer: updated));
        final latest = preferredLanguage;
        if (latest == null || latest == sent) return;
        sent = latest;
      }
    } on ApiException {
      return;
    } finally {
      _syncingLanguage = false;
      if (session != sessionId) unawaited(syncLanguage());
    }
  }
}
