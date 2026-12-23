import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';

class OtpState {
  const OtpState({
    this.validFor = 0,
    this.resendIn = 0,
    this.verifying = false,
    this.resending = false,
    this.expired = false,
    this.tries = 0,
    this.resentCount = 0,
    this.error,
    this.destination,
  });

  final int validFor;
  final int resendIn;
  final bool verifying;
  final bool resending;
  final bool expired;
  final int tries;
  final int resentCount;
  final String? error;
  final SignInDestination? destination;

  bool get busy => verifying || resending;

  OtpState copyWith({
    int? validFor,
    int? resendIn,
    bool? verifying,
    bool? resending,
    bool? expired,
    int? tries,
    int? resentCount,
    String? Function()? error,
    SignInDestination? destination,
  }) => OtpState(
    validFor: validFor ?? this.validFor,
    resendIn: resendIn ?? this.resendIn,
    verifying: verifying ?? this.verifying,
    resending: resending ?? this.resending,
    expired: expired ?? this.expired,
    tries: tries ?? this.tries,
    resentCount: resentCount ?? this.resentCount,
    error: error != null ? error() : this.error,
    destination: destination ?? this.destination,
  );
}

class OtpCubit extends Cubit<OtpState> with SafeEmit {
  OtpCubit(this._store, this._strings)
    : code = TextEditingController(text: _store.devOtpCode ?? ''),
      super(const OtpState()) {
    _tick();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  static const codeLength = 6;
  static const _maxAttempts = 5;

  final AppStore _store;
  final AppStrings Function() _strings;
  final TextEditingController code;
  late final Timer _ticker;

  bool get _complete => code.text.length == codeLength;

  int _remaining(int? seconds) {
    final sentAt = _store.otpSentAt;
    if (seconds == null || sentAt == null) return 0;
    final elapsed = DateTime.now().difference(sentAt).inMilliseconds;
    return ((seconds * 1000 - elapsed) / 1000).ceil().clamp(0, seconds);
  }

  void _tick() {
    final ticket = _store.otpTicket;
    emit(
      state.copyWith(
        validFor: state.expired ? 0 : _remaining(ticket?.expiresIn),
        resendIn: _remaining(ticket?.resendAfter),
      ),
    );
  }

  void codeChanged() {
    emit(state.copyWith(error: () => null));
    if (_complete) unawaited(verify());
  }

  Future<void> verify() async {
    if (state.busy) return;
    if (!_complete) {
      return emit(state.copyWith(error: () => _strings().otpShort));
    }
    emit(state.copyWith(verifying: true, error: () => null));
    try {
      final destination = await _store.verifyOtp(code.text);
      emit(state.copyWith(verifying: false, destination: destination));
    } on ApiException catch (e) {
      _onVerifyFailed(e);
    }
  }

  void _onVerifyFailed(ApiException e) {
    if (isClosed) return;
    if (!e.isNetwork) code.clear();
    final t = _strings();
    final invalid = e.code == ApiErrorCode.otpInvalid;
    final tries = state.tries + (invalid ? 1 : 0);
    emit(
      state.copyWith(
        verifying: false,
        expired: e.code == ApiErrorCode.otpExpired,
        tries: tries,
        error: () => switch (e.code) {
          ApiErrorCode.otpExpired => t.otpExp,
          ApiErrorCode.otpInvalid when tries < _maxAttempts => t.otpBad(
            n: _maxAttempts - tries,
          ),
          ApiErrorCode.otpInvalid || ApiErrorCode.tooManyRequests => t.otpLock,
          _ => apiErrorText(t, e),
        },
      ),
    );
    _tick();
  }

  Future<void> resend() async {
    _tick();
    if (state.resendIn > 0 || state.busy) return;
    emit(state.copyWith(resending: true, error: () => null));
    try {
      await _store.sendOtp(_store.phone);
      if (isClosed) return;
      code.text = _store.devOtpCode ?? '';
      emit(
        state.copyWith(
          resending: false,
          expired: false,
          tries: 0,
          resentCount: state.resentCount + 1,
        ),
      );
      _tick();
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          resending: false,
          error: () => apiErrorText(_strings(), e),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _ticker.cancel();
    code.dispose();
    return super.close();
  }
}
