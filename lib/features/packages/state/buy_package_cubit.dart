import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/data/models/package_request.dart';
import '../../../core/data/models/subscription.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';

enum BuyStep { summary, payment, result }

class BuyPackageState {
  const BuyPackageState({
    this.step = BuyStep.summary,
    this.payment = PaymentMethod.salon,
    this.busy = false,
    this.error,
    this.order,
  });

  final BuyStep step;
  final PaymentMethod payment;
  final bool busy;
  final String? error;
  final PackageRequest? order;

  bool get canPop => step != BuyStep.payment && !busy;

  BuyPackageState copyWith({
    BuyStep? step,
    PaymentMethod? payment,
    bool? busy,
    String? Function()? error,
    PackageRequest? order,
  }) => BuyPackageState(
    step: step ?? this.step,
    payment: payment ?? this.payment,
    busy: busy ?? this.busy,
    error: error != null ? error() : this.error,
    order: order ?? this.order,
  );
}

class BuyPackageCubit extends Cubit<BuyPackageState> with SafeEmit {
  BuyPackageCubit(this._store, this._strings, this._planId)
    : super(const BuyPackageState());

  final AppStore _store;
  final AppStrings Function() _strings;
  final int _planId;

  void selectPayment(PaymentMethod method) {
    if (state.busy) return;
    emit(state.copyWith(payment: method, error: () => null));
  }

  bool back() {
    if (state.busy) return false;
    if (state.step != BuyStep.payment) return true;
    emit(state.copyWith(step: BuyStep.summary, error: () => null));
    return false;
  }

  Future<void> next() async {
    if (state.busy) return;
    if (state.step == BuyStep.summary &&
        state.payment == PaymentMethod.online) {
      return emit(state.copyWith(step: BuyStep.payment));
    }
    emit(state.copyWith(busy: true, error: () => null));
    try {
      final order = await _store.requestPackage(_planId, state.payment);
      emit(state.copyWith(busy: false, step: BuyStep.result, order: order));
    } on ApiException catch (e) {
      emit(
        state.copyWith(busy: false, error: () => apiErrorText(_strings(), e)),
      );
    }
  }
}
