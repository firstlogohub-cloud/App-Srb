import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/data/app_store.dart';
import '../core/state/app_scope.dart';
import 'app_routes.dart';

abstract final class AppNavigator {
  static void replace(
    BuildContext context,
    String route, {
    Object? arguments,
  }) => Navigator.of(context).pushReplacementNamed(route, arguments: arguments);

  static void resetTo(BuildContext context, String route) =>
      Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);

  static void open(BuildContext context, SignInDestination destination) =>
      resetTo(context, switch (destination) {
        SignInDestination.phone => AppRoutes.phone,
        SignInDestination.unlinked => AppRoutes.unlinked,
        SignInDestination.app => AppRoutes.app,
        SignInDestination.pickSalon => AppRoutes.pickSalon,
      });

  static void enterSalon(BuildContext context, int salonId) {
    if (context.readStore.enterSalon(salonId)) {
      resetTo(context, AppRoutes.app);
    } else {
      Navigator.of(context).pushNamed(AppRoutes.accessDenied);
    }
  }

  static void logout(BuildContext context) {
    unawaited(context.readStore.logout());
    resetTo(context, AppRoutes.phone);
  }

  static void openBooking(
    BuildContext context, {
    int? preselectedServiceId,
    String? rescheduleRef,
  }) {
    final store = context.readStore;
    if (rescheduleRef != null && store.booking(rescheduleRef) == null) {
      return context.showToast(context.readT.bookingGone);
    }
    if (rescheduleRef == null && !(store.catalog?.hasServices ?? false)) {
      unawaited(store.refresh());
      return context.showToast(context.readT.loadErrT);
    }
    Navigator.of(context).pushNamed(
      AppRoutes.bookingFlow,
      arguments: BookingFlowArgs(
        preselectedServiceId: preselectedServiceId,
        rescheduleRef: rescheduleRef,
      ),
    );
  }

  static void openBuy(BuildContext context, int planId) =>
      Navigator.of(context).pushNamed(AppRoutes.buyFlow, arguments: planId);

  static void signInWithNumber(BuildContext context, String number) {
    unawaited(context.readStore.prefillPhone(number));
    resetTo(context, AppRoutes.phone);
  }

  static void openAccessDenied(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.accessDenied);

  static void openEditProfile(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.editProfile);

  static void openChangePhone(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.changePhone);

  static void openLoyalty(BuildContext context, int linkId) =>
      Navigator.of(context).pushNamed(AppRoutes.loyalty, arguments: linkId);

  static void openNotifications(BuildContext context) =>
      Navigator.of(context).pushNamed(AppRoutes.notifications);

  static void showTab(
    BuildContext context,
    AppTab tab, {
    PackagesSegment? packages,
    BookingsSegment? bookings,
  }) {
    context.readStore.openTab(tab, packages: packages, bookings: bookings);
    Navigator.of(context).popUntil((r) => r.settings.name == AppRoutes.app);
  }
}
