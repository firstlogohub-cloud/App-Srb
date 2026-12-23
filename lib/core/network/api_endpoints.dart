abstract final class ApiEndpoints {
  static const otpRequest = 'auth/otp/request/';
  static const otpVerify = 'auth/otp/verify/';
  static const tokenRefresh = 'auth/token/refresh/';
  static const logout = 'auth/logout/';

  static const me = 'me/';
  static const phoneRequest = 'me/phone/request/';
  static const phoneVerify = 'me/phone/verify/';
  static const devices = 'devices/';

  static const branches = 'branches/';
  static const bookings = 'bookings/';
  static const myPackages = 'my-packages/';
  static const packageRequests = 'package-requests/';
  static const loyalty = 'loyalty/';
  static const ratingOptions = 'ratings/options/';
  static const pendingRatings = 'ratings/pending/';
  static const notifications = 'notifications/';
  static const notificationsRead = 'notifications/read/';

  static String branch(int linkId) => '$branches$linkId/';
  static String services(int linkId) => '${branch(linkId)}services/';
  static String employees(int linkId) => '${branch(linkId)}employees/';
  static String quote(int linkId) => '${branch(linkId)}quote/';
  static String availability(int linkId) => '${branch(linkId)}availability/';
  static String branchBookings(int linkId) => '${branch(linkId)}bookings/';
  static String branchPackages(int linkId) => '${branch(linkId)}packages/';
  static String requestPackage(int linkId, int packageId) =>
      '${branchPackages(linkId)}$packageId/request/';
  static String cancelPackageRequest(int id) => '$packageRequests$id/cancel/';
  static String branchLoyalty(int linkId) => '${branch(linkId)}loyalty/';
  static String loyaltyHistory(int linkId) =>
      '${branchLoyalty(linkId)}history/';

  static String booking(String ref) => '$bookings${Uri.encodeComponent(ref)}/';
  static String cancelPreview(String ref) => '${booking(ref)}cancel-preview/';
  static String cancelBooking(String ref) => '${booking(ref)}cancel/';
  static String rateBooking(String ref) => '${booking(ref)}rating/';
  static String rescheduleBooking(String ref) => '${booking(ref)}reschedule/';
}
