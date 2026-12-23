import 'package:flutter/material.dart';

import '../features/account/screens/change_phone_screen.dart';
import '../features/account/screens/edit_profile_screen.dart';
import '../features/auth/screens/access_denied_screen.dart';
import '../features/auth/screens/activate_screen.dart';
import '../features/auth/screens/linked_screen.dart';
import '../features/auth/screens/scan_screen.dart';
import '../features/auth/screens/launch_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/auth/screens/phone_screen.dart';
import '../features/auth/screens/pick_salon_screen.dart';
import '../features/auth/screens/unlinked_screen.dart';
import '../features/bookings/screens/booking_flow_screen.dart';
import '../features/loyalty/screens/loyalty_screen.dart';
import '../features/packages/screens/buy_package_screen.dart';
import '../features/shell/screens/app_shell_screen.dart';
import 'app_page_routes.dart';
import 'app_routes.dart';
import '../features/notifications/screens/notifications_screen.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    return switch (settings.name) {
      AppRoutes.launch => FadePageRoute(
        settings: settings,
        builder: (_) => const LaunchScreen(),
      ),
      AppRoutes.otp => FadePageRoute(
        settings: settings,
        builder: (_) => const OtpScreen(),
      ),
      AppRoutes.unlinked => FadePageRoute(
        settings: settings,
        builder: (_) => const UnlinkedScreen(),
      ),
      AppRoutes.activate => FadePageRoute(
        settings: settings,
        builder: (_) => ActivateScreen(
          args: args is ActivateArgs ? args : const ActivateArgs(),
        ),
      ),
      AppRoutes.scan => FadePageRoute(
        settings: settings,
        builder: (_) => const ScanScreen(),
      ),
      AppRoutes.linked => FadePageRoute(
        settings: settings,
        builder: (_) => LinkedScreen(salonId: args! as int),
      ),
      AppRoutes.pickSalon => FadePageRoute(
        settings: settings,
        builder: (_) => const PickSalonScreen(),
      ),
      AppRoutes.accessDenied => OverlayPageRoute(
        settings: settings,
        builder: (_) => const AccessDeniedScreen(),
      ),
      AppRoutes.app => FadePageRoute(
        settings: settings,
        builder: (_) => const AppShellScreen(),
      ),
      AppRoutes.bookingFlow => OverlayPageRoute(
        settings: settings,
        builder: (_) => BookingFlowScreen(
          args: args is BookingFlowArgs ? args : const BookingFlowArgs(),
        ),
      ),
      AppRoutes.buyFlow => OverlayPageRoute(
        settings: settings,
        builder: (_) => BuyPackageScreen(planId: args! as int),
      ),
      AppRoutes.editProfile => OverlayPageRoute(
        settings: settings,
        builder: (_) => const EditProfileScreen(),
      ),
      AppRoutes.changePhone => OverlayPageRoute(
        settings: settings,
        builder: (_) => const ChangePhoneScreen(),
      ),
      AppRoutes.notifications => OverlayPageRoute(
        settings: settings,
        builder: (_) => const NotificationsScreen(),
      ),
      AppRoutes.loyalty => OverlayPageRoute(
        settings: settings,
        builder: (_) => LoyaltyScreen(linkId: args! as int),
      ),
      _ => FadePageRoute(
        settings: settings,
        builder: (_) => const PhoneScreen(),
      ),
    };
  }
}
