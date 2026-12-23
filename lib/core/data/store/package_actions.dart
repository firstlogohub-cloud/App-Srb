import 'dart:async';

import '../../network/api_exception.dart';
import '../models/package_request.dart';
import '../models/subscription.dart';
import 'salon_loading.dart';
import 'store_core.dart';
import 'store_types.dart';

mixin PackageActions on StoreCore, SalonLoading {
  bool _requesting = false;

  List<PackageRequest> get _requests => state.packageRequests ?? const [];

  Future<PackageRequest> requestPackage(int planId, PaymentMethod method) =>
      _exclusive(() async {
        final salon = salonId;
        if (salon == null) throw const SessionChanged();
        final known = {for (final r in _requests) r.id};
        try {
          return _saveRequest(
            await run(() => services.packages.request(salon, planId, method)),
          );
        } on ApiException catch (e) {
          if (e.outcomeUnknown) {
            final received = (await _latestRequests())
                ?.where(
                  (r) =>
                      !known.contains(r.id) &&
                      r.isPending &&
                      r.salonId == salon &&
                      r.packageId == planId,
                )
                .firstOrNull;
            if (received != null) return _saveRequest(received);
          }
          unawaited(refreshAccount());
          rethrow;
        }
      });

  Future<void> cancelPackageRequest(String subscriptionId) =>
      _exclusive(() async {
        final request = _requests
            .where((r) => r.subscriptionId == subscriptionId)
            .firstOrNull;
        if (request == null) {
          throw const ApiException(ApiFailureKind.notFound);
        }
        try {
          _saveRequest(
            await run(() => services.packages.cancelRequest(request.id)),
          );
        } on ApiException catch (e) {
          if (e.outcomeUnknown || e.code == ApiErrorCode.requestNotPending) {
            final current = (await _latestRequests())
                ?.where((r) => r.id == request.id)
                .firstOrNull;
            if (current != null) _saveRequest(current);
            if (current?.status == PackageRequestStatus.cancelled) return;
          }
          rethrow;
        }
      });

  Future<T> _exclusive<T>(Future<T> Function() action) async {
    if (_requesting) throw const RequestStillRunning();
    _requesting = true;
    try {
      return await action();
    } finally {
      _requesting = false;
    }
  }

  Future<List<PackageRequest>?> _latestRequests() async {
    try {
      return (await run(services.packages.requests)).results;
    } on ApiException {
      return null;
    }
  }

  PackageRequest _saveRequest(PackageRequest request) {
    emit(
      state.copyWith(
        packageRequests: [
          request,
          ..._requests.where((r) => r.id != request.id),
        ],
      ),
    );
    unawaited(refreshAccount());
    return request;
  }
}
