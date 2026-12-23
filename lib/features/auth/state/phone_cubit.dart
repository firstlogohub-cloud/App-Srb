import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';

enum PhoneStatus { editing, sending, sent, notRegistered }

class PhoneState {
  const PhoneState({
    this.status = PhoneStatus.editing,
    this.error,
    this.failure,
  });

  final PhoneStatus status;
  final PhoneError? error;
  final ApiException? failure;

  bool get sending => status == PhoneStatus.sending;

  String? errorText(AppStrings t) => switch (error) {
    PhoneError.empty => t.emptyPhone,
    PhoneError.invalid => t.badPhone,
    null => failure == null ? null : apiErrorText(t, failure!),
  };
}

class PhoneCubit extends Cubit<PhoneState> with SafeEmit {
  PhoneCubit(this._store)
    : input = TextEditingController(text: _store.editablePhone),
      super(const PhoneState());

  final AppStore _store;
  final TextEditingController input;

  void clearError() => emit(
    PhoneState(
      status: state.sending ? PhoneStatus.sending : PhoneStatus.editing,
    ),
  );

  Future<void> send() async {
    if (state.sending) return;
    final error = _store.validatePhone(input.text);
    if (error != null) return emit(PhoneState(error: error));
    emit(const PhoneState(status: PhoneStatus.sending));
    try {
      await _store.sendOtp(input.text);
      emit(const PhoneState(status: PhoneStatus.sent));
    } on ApiException catch (e) {
      emit(
        e.code == ApiErrorCode.notRegistered
            ? const PhoneState(status: PhoneStatus.notRegistered)
            : PhoneState(failure: e),
      );
    }
  }

  @override
  Future<void> close() {
    input.dispose();
    return super.close();
  }
}
