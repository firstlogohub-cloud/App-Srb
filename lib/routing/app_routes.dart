abstract final class AppRoutes {
  static const launch = '/launch';
  static const phone = '/';
  static const otp = '/otp';
  static const unlinked = '/unlinked';
  static const activate = '/activate';
  static const scan = '/scan';
  static const linked = '/linked';
  static const pickSalon = '/pick-salon';
  static const accessDenied = '/access-denied';

  static const app = '/app';

  static const bookingFlow = '/booking';
  static const buyFlow = '/buy';
  static const editProfile = '/edit-profile';
  static const loyalty = '/loyalty';
  static const notifications = '/notifications';
  static const changePhone = '/change-phone';
}

class BookingFlowArgs {
  const BookingFlowArgs({this.preselectedServiceId, this.rescheduleRef});

  final int? preselectedServiceId;

  final String? rescheduleRef;
}

class ActivateArgs {
  const ActivateArgs({this.scannedCode, this.scanError});

  final String? scannedCode;

  final String? scanError;
}
