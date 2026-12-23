import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/app_store.dart';
import '../../../core/l10n/api_error_text.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/state/safe_emit.dart';

enum EditProfileStatus { editing, saving, saved }

class EditProfileState {
  const EditProfileState({
    this.status = EditProfileStatus.editing,
    this.city = '',
    this.birthDate,
    this.error,
  });

  final EditProfileStatus status;
  final String city;
  final DateTime? birthDate;
  final String? error;

  bool get busy => status != EditProfileStatus.editing;

  EditProfileState copyWith({
    EditProfileStatus? status,
    String? city,
    DateTime? birthDate,
    String? Function()? error,
  }) => EditProfileState(
    status: status ?? this.status,
    city: city ?? this.city,
    birthDate: birthDate ?? this.birthDate,
    error: error != null ? error() : this.error,
  );
}

class EditProfileCubit extends Cubit<EditProfileState> with SafeEmit {
  EditProfileCubit(this._store, this._strings)
    : name = TextEditingController(text: _store.customer?.name ?? ''),
      email = TextEditingController(text: _store.customer?.email ?? ''),
      super(
        EditProfileState(
          city: _store.customer?.city ?? '',
          birthDate: _store.customer?.birthDate,
        ),
      );

  final AppStore _store;
  final AppStrings Function() _strings;
  final TextEditingController name;
  final TextEditingController email;

  void clearError() => emit(state.copyWith(error: () => null));

  void selectCity(String id) => emit(state.copyWith(city: id));

  void pickBirthDate(DateTime date) =>
      emit(state.copyWith(birthDate: date, error: () => null));

  Future<void> save() async {
    if (state.busy) return;
    final t = _strings();
    final invalid = _store.validateProfile(name.text, email.text);
    if (invalid != null) {
      return _fail(switch (invalid) {
        ProfileError.name => t.nameErr,
        ProfileError.email => t.emailErr,
      });
    }
    emit(state.copyWith(status: EditProfileStatus.saving, error: () => null));
    try {
      await _store.saveProfile(
        name: name.text,
        email: email.text,
        city: state.city,
        birthDate: state.birthDate,
      );
      emit(state.copyWith(status: EditProfileStatus.saved));
    } on ApiException catch (e) {
      _fail(apiErrorText(t, e));
    }
  }

  void _fail(String message) => emit(
    state.copyWith(status: EditProfileStatus.editing, error: () => message),
  );

  @override
  Future<void> close() {
    name.dispose();
    email.dispose();
    return super.close();
  }
}
