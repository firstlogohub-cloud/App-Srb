import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../features/auth/data/auth_models.dart';
import '../../../features/auth/data/auth_service.dart';
import '../../network/api_exception.dart';
import '../../storage/secure_storage_service.dart';
import '../../utils/parallel_wait.dart';
import '../../utils/phone_number.dart';
import 'profile_actions.dart';
import 'salon_loading.dart';
import 'store_core.dart';
import 'store_types.dart';
import 'push_actions.dart';

mixin SessionActions on StoreCore, ProfileActions, SalonLoading, PushActions {
  VoidCallback? onSessionExpired;
  PhoneNumber? _phoneNumber;

  String? get devOtpCode => services.acceptsDevOtp ? otpTicket?.devCode : null;

  Future<void> prefillPhone(String number) async {
    final fromServer = customer != null && number == customer!.phone;
    final done = logout();
    final parsed = PhoneNumber.tryParse(fromServer ? '+$number' : number);
    emit(state.copyWith(phone: parsed?.stored ?? number));
    await done;
  }

  PhoneError? validatePhone(String raw) {
    if (raw.trim().isEmpty) return PhoneError.empty;
    return PhoneNumber.tryParse(raw) == null ? PhoneError.invalid : null;
  }

  String get editablePhone {
    final number = PhoneNumber.tryParse(phone);
    if (number != null) return number.editable;
    return phone;
  }

  OtpRequest _otpRequest(PhoneNumber number) =>
      OtpRequest(countryCode: number.countryCode, phone: number.requestPhone);

  Future<void> sendOtp(String raw) async {
    final number = PhoneNumber.tryParse(raw);
    if (number == null) {
      throw const ApiException(
        ApiFailureKind.validation,
        code: ApiErrorCode.invalidPhone,
      );
    }
    emit(state.copyWith(phone: number.stored));
    final ticket = await run(
      () => services.auth.requestOtp(_otpRequest(number)),
    );
    _phoneNumber = number;
    final sentAt = DateTime.now();
    emit(
      state.copyWith(
        phone: number.stored,
        otpTicket: () => ticket,
        otpSentAt: () => sentAt,
      ),
    );
  }

  Future<SignInDestination> verifyOtp(String code) async {
    final number = _phoneNumber ?? PhoneNumber.tryParse(phone);
    if (number == null) throw const SessionChanged();
    final session = await run(
      () => services.auth.verifyOtp(
        OtpVerifyRequest(
          otp: _otpRequest(number),
          code: code,
          language: preferredLanguage,
        ),
      ),
    );
    final customer = session.customer;
    final branches = session.branches;
    if (customer == null || branches == null) {
      emit(state.copyWith(otpTicket: () => null, otpSentAt: () => null));
      return restoreSession();
    }
    emit(
      state.copyWith(
        customer: customer,
        salons: [for (final b in branches) b.toSalon()],
        otpTicket: () => null,
        otpSentAt: () => null,
      ),
    );
    return _destination();
  }

  Future<SignInDestination> restoreSession() async {
    if (services.session.tokens == null && !await services.session.restore()) {
      return SignInDestination.phone;
    }
    final (profile, branches) = await run(
      () => (
        services.profile.me(),
        services.branches.branches(),
      ).wait.unwrapped(),
    );
    emit(
      state.copyWith(
        customer: profile,
        salons: [for (final b in branches) b.toSalon()],
      ),
    );
    return _destination();
  }

  Future<SignInDestination> _destination() async {
    unawaited(syncLanguage());
    unawaited(startPush());
    if (salons.isEmpty) return SignInDestination.unlinked;
    final last = int.tryParse(
      await services.storage.read(StorageKeys.lastLinkId) ?? '',
    );
    if (last != null && enterSalon(last)) return SignInDestination.app;
    unawaited(loadAccount());
    return SignInDestination.pickSalon;
  }

  Future<LogoutResult> logout() async {
    final request = services.auth.logout();
    clearSession();
    final result = await request;
    if (!result.localCleared) {
      onNotice?.call(AppNotice.signOutIncompleteOnDevice);
    } else if (result.outcome == LogoutOutcome.unconfirmed) {
      onNotice?.call(AppNotice.signOutUnconfirmed);
    }
    return result;
  }

  @protected
  void clearSession() {
    sessionId++;
    invalidateLoads();
    _phoneNumber = null;
    emit(state.signedOut());
    unawaited(
      services.storage.delete(StorageKeys.lastLinkId).catchError((Object _) {}),
    );
  }
}
