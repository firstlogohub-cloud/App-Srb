import 'package:dio/dio.dart';

import '../../features/account/data/profile_service.dart';
import '../../features/auth/data/auth_service.dart';
import '../../features/bookings/data/booking_service.dart';
import '../../features/loyalty/data/loyalty_service.dart';
import '../../features/notifications/data/device_service.dart';
import '../../features/notifications/data/notification_service.dart';
import '../../features/packages/data/package_service.dart';
import '../../features/ratings/data/rating_service.dart';
import '../../features/salons/data/branch_service.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../push/push_messaging.dart';
import '../storage/namespaced_storage.dart';
import '../storage/secure_storage_service.dart';
import '../storage/session_manager.dart';

class AppServices {
  AppServices._(
    ApiClient client,
    this.session,
    this.storage, {
    required this.acceptsDevOtp,
    required this.push,
    required this.appVersion,
  }) : auth = AuthService(client, session),
       profile = ProfileService(client),
       branches = BranchService(client),
       bookings = BookingService(client),
       packages = PackageService(client),
       loyalty = LoyaltyService(client),
       ratings = RatingService(client),
       devices = DeviceService(client),
       notifications = NotificationService(client);

  factory AppServices.create({
    required AppConfig config,
    required KeyValueStorage storage,
    required String Function() languageCode,
    HttpClientAdapter? adapter,
    PushMessaging push = const NoPushMessaging(),
    String appVersion = '',
  }) {
    final namespace = config.storageNamespace;
    final store = namespace.isEmpty
        ? storage
        : NamespacedStorage(storage, namespace);
    final session = SessionManager(store);
    return AppServices._(
      ApiClient(
        config: config,
        session: session,
        languageCode: languageCode,
        adapter: adapter,
      ),
      session,
      store,
      acceptsDevOtp: !config.isProduction,
      push: push,
      appVersion: appVersion,
    );
  }

  final SessionManager session;
  final bool acceptsDevOtp;
  final KeyValueStorage storage;
  final AuthService auth;
  final ProfileService profile;
  final BranchService branches;
  final BookingService bookings;
  final PackageService packages;
  final LoyaltyService loyalty;
  final RatingService ratings;
  final DeviceService devices;
  final NotificationService notifications;
  final PushMessaging push;
  final String appVersion;
}
