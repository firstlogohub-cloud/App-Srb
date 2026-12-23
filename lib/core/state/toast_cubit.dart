import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

class ToastCubit extends Cubit<String?> {
  ToastCubit() : super(null);

  Timer? _timer;

  void show(String message) {
    _timer?.cancel();
    emit(message);
    _timer = Timer(const Duration(milliseconds: 2800), () => emit(null));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
