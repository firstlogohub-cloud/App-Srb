import '../../features/account/data/profile_models.dart';
import '../../features/auth/data/auth_models.dart';
import '../../features/loyalty/data/loyalty_models.dart';
import '../network/api_exception.dart';
import 'models/booking.dart';
import 'models/package_request.dart';
import 'models/salon.dart';
import 'models/subscription.dart';

enum AppTab { home, packages, bookings, account }

enum PackagesSegment { mine, shop }

enum BookingsSegment { upcoming, past }

enum SalonResource {
  details,
  services,
  employees,
  offers,
  upcoming,
  past,
  packages,
  requests;

  bool get isCatalog => index <= offers.index;
}

class AppState {
  const AppState({
    this.offline = false,
    this.planFilter,
    this.loading = false,
    this.loadError,
    this.phone = '',
    this.otpTicket,
    this.otpSentAt,
    this.customer,
    this.salons = const [],
    this.salonId,
    this.catalog,
    this.upcoming,
    this.past,
    this.packages,
    this.packageRequests,
    this.loyalty,
    this.pendingRatings = const [],
    this.unreadNotifications = 0,
    this.hiddenRatePrompts = const {},
    this.resourceErrors = const {},
    this.tab = AppTab.home,
    this.packagesSegment = PackagesSegment.mine,
    this.bookingsSegment = BookingsSegment.upcoming,
  });

  final bool offline;
  final PlanKind? planFilter;
  final bool loading;
  final ApiException? loadError;
  final String phone;
  final OtpTicket? otpTicket;
  final DateTime? otpSentAt;
  final ProfileDto? customer;
  final List<Salon> salons;
  final int? salonId;
  final SalonCatalog? catalog;
  final List<Booking>? upcoming;
  final List<Booking>? past;
  final List<Subscription>? packages;
  final List<PackageRequest>? packageRequests;
  final List<LoyaltyAccount>? loyalty;
  final List<Booking> pendingRatings;
  final int unreadNotifications;
  final Set<String> hiddenRatePrompts;
  final Map<SalonResource, ApiException> resourceErrors;
  final AppTab tab;
  final PackagesSegment packagesSegment;
  final BookingsSegment bookingsSegment;

  AppState signedOut() => AppState(
    offline: offline,
    planFilter: planFilter,
    packagesSegment: packagesSegment,
    bookingsSegment: bookingsSegment,
  );

  AppState withResourceError(SalonResource resource, ApiException? error) =>
      copyWith(
        resourceErrors: {
          for (final entry in resourceErrors.entries)
            if (entry.key != resource) entry.key: entry.value,
          resource: ?error,
        },
      );

  AppState copyWith({
    bool? offline,
    PlanKind? Function()? planFilter,
    bool? loading,
    ApiException? Function()? loadError,
    String? phone,
    OtpTicket? Function()? otpTicket,
    DateTime? Function()? otpSentAt,
    ProfileDto? customer,
    List<Salon>? salons,
    int? salonId,
    SalonCatalog? Function()? catalog,
    List<Booking>? upcoming,
    List<Booking>? past,
    List<Subscription>? packages,
    List<PackageRequest>? packageRequests,
    List<LoyaltyAccount>? loyalty,
    List<Booking>? pendingRatings,
    int? unreadNotifications,
    Set<String>? hiddenRatePrompts,
    Map<SalonResource, ApiException>? resourceErrors,
    AppTab? tab,
    PackagesSegment? packagesSegment,
    BookingsSegment? bookingsSegment,
  }) => AppState(
    offline: offline ?? this.offline,
    planFilter: planFilter != null ? planFilter() : this.planFilter,
    loading: loading ?? this.loading,
    loadError: loadError != null ? loadError() : this.loadError,
    phone: phone ?? this.phone,
    otpTicket: otpTicket != null ? otpTicket() : this.otpTicket,
    otpSentAt: otpSentAt != null ? otpSentAt() : this.otpSentAt,
    customer: customer ?? this.customer,
    salons: salons ?? this.salons,
    salonId: salonId ?? this.salonId,
    catalog: catalog != null ? catalog() : this.catalog,
    upcoming: upcoming ?? this.upcoming,
    past: past ?? this.past,
    packages: packages ?? this.packages,
    packageRequests: packageRequests ?? this.packageRequests,
    loyalty: loyalty ?? this.loyalty,
    pendingRatings: pendingRatings ?? this.pendingRatings,
    unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    hiddenRatePrompts: hiddenRatePrompts ?? this.hiddenRatePrompts,
    resourceErrors: resourceErrors ?? this.resourceErrors,
    tab: tab ?? this.tab,
    packagesSegment: packagesSegment ?? this.packagesSegment,
    bookingsSegment: bookingsSegment ?? this.bookingsSegment,
  );
}
