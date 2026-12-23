import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../features/account/data/profile_models.dart';
import '../../../features/auth/data/auth_models.dart';
import '../../network/api_exception.dart';
import '../../pending/pending_backend.dart';
import '../../state/safe_emit.dart';
import '../app_services.dart';
import '../app_state.dart';
import '../models/salon.dart';
import 'store_types.dart';

abstract class StoreCore extends Cubit<AppState> with SafeEmit {
  StoreCore(this.services, this.pending) : super(const AppState());

  @protected
  final AppServices services;
  @protected
  final PendingBackend pending;
  @protected
  int sessionId = 0;
  @protected
  bool forcedOffline = false;

  void Function(AppNotice notice)? onNotice;

  bool get offline => state.offline;
  PlanKind? get planFilter => state.planFilter;
  bool get loading => state.loading;
  ApiException? get loadError => state.loadError;
  String get phone => state.phone;
  OtpTicket? get otpTicket => state.otpTicket;
  DateTime? get otpSentAt => state.otpSentAt;
  ProfileDto? get customer => state.customer;
  List<Salon> get salons => state.salons;
  int? get salonId => state.salonId;
  SalonCatalog? get catalog => state.catalog;
  AppTab get tab => state.tab;
  PackagesSegment get packagesSegment => state.packagesSegment;
  BookingsSegment get bookingsSegment => state.bookingsSegment;

  Salon? get salon => salonOf(salonId);

  bool get isMultiSalon => salons.length > 1;

  Salon? salonOf(int? id) => salons.where((s) => s.id == id).firstOrNull;

  bool get accountLoaded => state.upcoming != null && state.packages != null;

  String get accountPhone => customer?.phone ?? phone;

  ApiException? resourceError(SalonResource resource) =>
      state.resourceErrors[resource];

  @protected
  int get customerId => customer?.id ?? (throw const SessionChanged());

  @protected
  Future<T> run<T>(Future<T> Function() action) async {
    final session = sessionId;
    if (forcedOffline) {
      throw const ApiException(ApiFailureKind.connection);
    }
    try {
      final result = await action();
      _setOffline(false);
      if (session != sessionId) throw const SessionChanged();
      return result;
    } on ApiException catch (e) {
      _setOffline(e.kind == ApiFailureKind.connection);
      if (session != sessionId) throw const SessionChanged();
      rethrow;
    }
  }

  void _setOffline(bool value) {
    if (offline == value || forcedOffline) return;
    emit(state.copyWith(offline: value));
  }
}
