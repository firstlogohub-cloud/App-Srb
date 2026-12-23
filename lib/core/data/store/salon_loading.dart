import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../features/bookings/data/booking_service.dart';
import '../../../features/loyalty/data/loyalty_models.dart';
import '../../../features/packages/data/package_service.dart';
import '../../config/dev_tools_config.dart';
import '../../network/api_exception.dart';
import '../../storage/secure_storage_service.dart';
import '../app_state.dart';
import '../models/salon.dart';
import 'profile_actions.dart';
import 'store_core.dart';
import 'store_types.dart';
import 'notification_actions.dart';

mixin SalonLoading on StoreCore, ProfileActions, NotificationActions {
  int _salonLoad = 0;
  int _accountLoad = 0;
  int _catalogLoad = 0;
  int _loyaltyLoad = 0;
  int _ratingLoad = 0;

  void setOffline(bool value) {
    if (!DevToolsConfig.enabled) return;
    forcedOffline = value;
    emit(state.copyWith(offline: value));
    if (!value) unawaited(refresh());
  }

  bool enterSalon(int id) {
    if (salonOf(id) == null) return false;
    emit(
      state.copyWith(
        salonId: id,
        catalog: () => null,
        resourceErrors: {
          for (final entry in state.resourceErrors.entries)
            if (!entry.key.isCatalog) entry.key: entry.value,
        },
        tab: AppTab.home,
        packagesSegment: PackagesSegment.mine,
        bookingsSegment: BookingsSegment.upcoming,
        planFilter: () => null,
      ),
    );
    unawaited(
      services.storage
          .write(StorageKeys.lastLinkId, '$id')
          .catchError((Object _) {}),
    );
    unawaited(loadSalon());
    return true;
  }

  Future<void> loadSalon() async {
    final id = salonId;
    if (id == null) return;
    final load = ++_salonLoad;
    unawaited(loadLoyalty());
    unawaited(loadNotificationCount());
    unawaited(loadPendingRatings());
    emit(state.copyWith(loading: true, loadError: () => null));
    try {
      final (catalogError, accountError) = await (
        _loadCatalog(id),
        loadAccount(),
      ).wait;
      if (load == _salonLoad && catalog == null && accountError != null) {
        emit(state.copyWith(loadError: () => catalogError ?? accountError));
      }
    } finally {
      if (load == _salonLoad) {
        emit(state.copyWith(loading: false));
      }
    }
  }

  Future<ApiException?> refresh() async {
    final id = salonId;
    if (id == null || loading) return null;
    unawaited(syncLanguage());
    if (loadError != null) {
      await loadSalon();
      return null;
    }
    unawaited(loadLoyalty());
    unawaited(loadPendingRatings());
    unawaited(loadNotificationCount());
    final (catalogError, accountError) = await (
      _loadCatalog(id),
      loadAccount(),
    ).wait;
    return catalogError ?? accountError;
  }

  Future<ApiException?> _fetch<T>(
    SalonResource resource,
    Future<T> Function() request,
    bool Function() isCurrent,
    AppState Function(T) apply, {
    required bool Function() hasData,
    bool Function(T)? isComplete,
  }) async {
    try {
      final value = await run(request);
      if (!isCurrent()) return null;
      final complete = isComplete == null || isComplete(value);
      emit(
        apply(value).withResourceError(
          resource,
          complete ? null : const ApiException.unexpectedFormat(),
        ),
      );
      return null;
    } on ApiException catch (e) {
      if (!isCurrent() || e is SessionChanged) return e;
      if (!hasData()) {
        emit(state.withResourceError(resource, e));
      }
      return e;
    }
  }

  Future<ApiException?> _loadCatalog(int id) async {
    final load = ++_catalogLoad;
    bool current() => load == _catalogLoad && id == salonId;
    SalonCatalog base() => catalog ?? const SalonCatalog();
    final errors = await Future.wait([
      _fetch(
        SalonResource.details,
        () => services.branches.details(id),
        current,
        (details) => state.copyWith(
          salons: [
            for (final s in salons)
              s.id == id ? s.withLogo(details.branch.logoUrl) : s,
          ],
          catalog: () => base().copyWith(
            policyHours: details.cancelFreeHours,
            contact: details.toContact(),
            workingHours: details.workingHours,
          ),
        ),
        hasData: () => catalog?.contact != null,
      ),
      _fetch(
        SalonResource.services,
        () => services.branches.services(id),
        current,
        (response) => state.copyWith(
          catalog: () => base().copyWith(
            services: [for (final s in response.results) s.toSalonService()],
          ),
        ),
        hasData: () => catalog?.hasServices ?? false,
        isComplete: (response) => response.isComplete,
      ),
      _fetch(
        SalonResource.employees,
        () => services.branches.employees(id),
        current,
        (response) => state.copyWith(
          catalog: () => base().copyWith(
            staff: [for (final e in response.results) e.toStaffMember()],
          ),
        ),
        hasData: () => catalog?.hasStaff ?? false,
        isComplete: (response) => response.isComplete,
      ),
      _fetch(
        SalonResource.offers,
        () => services.packages.offers(id),
        current,
        (response) => state.copyWith(
          catalog: () => base().copyWith(
            plans: [for (final o in response.results) o.toPlan()],
          ),
        ),
        hasData: () => catalog?.hasPlans ?? false,
        isComplete: (response) => response.isComplete,
      ),
    ]);
    return errors.nonNulls.firstOrNull;
  }

  @protected
  Future<ApiException?> loadAccount() async {
    final load = ++_accountLoad;
    bool current() => load == _accountLoad;
    final errors = await Future.wait([
      _fetch(
        SalonResource.upcoming,
        () => services.bookings.list(BookingScope.upcoming),
        current,
        (response) => state.copyWith(
          upcoming: [for (final b in response.results) b.toBooking()],
        ),
        hasData: () => state.upcoming != null,
        isComplete: (response) => response.isComplete,
      ),
      _fetch(
        SalonResource.past,
        () => services.bookings.list(BookingScope.past),
        current,
        (response) => state.copyWith(
          past: [for (final b in response.results) b.toBooking()],
        ),
        hasData: () => state.past != null,
        isComplete: (response) => response.isComplete,
      ),
      _fetch(
        SalonResource.packages,
        () => services.packages.owned(OwnedPackageFilter.all),
        current,
        (response) => state.copyWith(
          packages: [for (final p in response.results) p.toSubscription()],
        ),
        hasData: () => state.packages != null,
        isComplete: (response) => response.isComplete,
      ),
      _fetch(
        SalonResource.requests,
        services.packages.requests,
        current,
        (response) => state.copyWith(packageRequests: response.results),
        hasData: () => state.packageRequests != null,
        isComplete: (response) => response.isComplete,
      ),
    ]);
    return errors.nonNulls.firstOrNull;
  }

  @protected
  Future<void> loadPendingRatings() async {
    final load = ++_ratingLoad;
    try {
      final visits = await run(services.ratings.pending);
      if (load != _ratingLoad) return;
      emit(
        state.copyWith(pendingRatings: [for (final b in visits) b.toBooking()]),
      );
    } on ApiException {
      return;
    }
  }

  @protected
  Future<void> loadLoyalty() async {
    final load = ++_loyaltyLoad;
    try {
      final accounts = await run(services.loyalty.accounts);
      if (load == _loyaltyLoad) emit(state.copyWith(loyalty: accounts));
    } on ApiException {
      return;
    }
  }

  Future<LoyaltyAccount?> loyaltyDetails(int linkId) =>
      run(() => services.loyalty.details(linkId));

  Future<LoyaltyHistoryPage> loyaltyHistory(int linkId, int offset) =>
      run(() => services.loyalty.history(linkId, offset: offset));

  Future<bool> refreshAccount() async {
    unawaited(loadNotificationCount());
    return await loadAccount() == null;
  }

  @protected
  void invalidateLoads() {
    _salonLoad++;
    _accountLoad++;
    _catalogLoad++;
    _loyaltyLoad++;
    _ratingLoad++;
  }
}
