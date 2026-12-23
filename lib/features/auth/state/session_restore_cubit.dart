import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';

class SessionRestoreState {
  const SessionRestoreState({this.busy = false, this.error, this.destination});

  final bool busy;
  final ApiException? error;
  final SignInDestination? destination;
}

class SessionRestoreCubit extends Cubit<SessionRestoreState> with SafeEmit {
  SessionRestoreCubit(this._store) : super(const SessionRestoreState());

  final AppStore _store;

  Future<void> restore() async {
    if (state.busy) return;
    emit(const SessionRestoreState(busy: true));
    try {
      final destination = await _store.restoreSession();
      emit(SessionRestoreState(destination: destination));
    } on ApiException catch (e) {
      emit(SessionRestoreState(error: e));
    }
  }
}
