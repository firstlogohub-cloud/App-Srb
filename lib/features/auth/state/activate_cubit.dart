import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';

class ActivateState {
  const ActivateState({this.busy = false, this.error, this.salonId});

  final bool busy;
  final String? error;
  final int? salonId;
}

class ActivateCubit extends Cubit<ActivateState> with SafeEmit {
  ActivateCubit(
    this._store,
    this._strings, {
    String? scannedCode,
    String? scanError,
  }) : code = TextEditingController(text: scannedCode ?? ''),
       super(ActivateState(error: scanError)) {
    if (scannedCode != null) activate();
  }

  static const codeLength = 6;

  final AppStore _store;
  final AppStrings Function() _strings;
  final TextEditingController code;

  void clearError() => emit(ActivateState(busy: state.busy));

  Future<void> activate() async {
    if (state.busy) return;
    if (code.text.length < codeLength) {
      return emit(ActivateState(error: _strings().actShort));
    }
    emit(const ActivateState(busy: true));
    try {
      final salonId = await _store.redeemInvitation(code.text);
      emit(ActivateState(salonId: salonId));
    } on ApiException catch (e) {
      emit(ActivateState(error: apiErrorText(_strings(), e)));
    }
  }

  @override
  Future<void> close() {
    code.dispose();
    return super.close();
  }
}
