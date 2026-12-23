import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';
import '../../../core/utils/phone_number.dart';

enum ChangePhoneStep { number, code, done }

class ChangePhoneState {
  const ChangePhoneState({
    this.step = ChangePhoneStep.number,
    this.busy = false,
    this.error,
    this.number,
  });

  final ChangePhoneStep step;
  final bool busy;
  final String? error;
  final PhoneNumber? number;

  ChangePhoneState copyWith({
    ChangePhoneStep? step,
    bool? busy,
    String? Function()? error,
    PhoneNumber? number,
  }) => ChangePhoneState(
    step: step ?? this.step,
    busy: busy ?? this.busy,
    error: error != null ? error() : this.error,
    number: number ?? this.number,
  );
}

class ChangePhoneCubit extends Cubit<ChangePhoneState> with SafeEmit {
  ChangePhoneCubit(this._store, this._strings)
    : super(const ChangePhoneState());

  static const codeLength = 6;

  final AppStore _store;
  final AppStrings Function() _strings;
  final input = TextEditingController();
  final code = TextEditingController();

  void clearError() => emit(state.copyWith(error: () => null));

  void editNumber() {
    code.clear();
    emit(const ChangePhoneState());
  }

  Future<void> sendCode() async {
    if (state.busy) return;
    final t = _strings();
    final number = PhoneNumber.tryParse(input.text);
    if (input.text.trim().isEmpty) return _fail(t.emptyPhone);
    if (number == null) return _fail(t.badPhone);
    if (_store.isCurrentPhone(number)) return _fail(t.samePhone);
    await _attempt(() async {
      await _store.requestPhoneChange(number);
      code.clear();
      emit(ChangePhoneState(step: ChangePhoneStep.code, number: number));
    });
  }

  Future<void> confirm() async {
    final number = state.number;
    if (state.busy || number == null) return;
    if (code.text.length != codeLength) return _fail(_strings().otpT);
    await _attempt(() async {
      await _store.confirmPhoneChange(number, code.text);
      emit(state.copyWith(step: ChangePhoneStep.done, busy: false));
    });
  }

  Future<void> _attempt(Future<void> Function() action) async {
    emit(state.copyWith(busy: true, error: () => null));
    try {
      await action();
    } on ApiException catch (e) {
      _fail(apiErrorText(_strings(), e));
    }
  }

  void _fail(String message) =>
      emit(state.copyWith(busy: false, error: () => message));

  @override
  Future<void> close() {
    input.dispose();
    code.dispose();
    return super.close();
  }
}
