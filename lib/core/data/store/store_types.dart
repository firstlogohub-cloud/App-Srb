import '../../network/api_exception.dart';

enum PhoneError { empty, invalid }

enum ProfileError { name, email }

enum SignInDestination { phone, unlinked, app, pickSalon }

enum AppNotice { signOutUnconfirmed, signOutIncompleteOnDevice, signInNotSaved }

class RequestStillRunning extends ApiException {
  const RequestStillRunning() : super(ApiFailureKind.conflict);
}

class EarlierBookingFound extends ApiException {
  const EarlierBookingFound() : super(ApiFailureKind.conflict);
}

class SessionChanged extends ApiException {
  const SessionChanged() : super(ApiFailureKind.unauthorized);
}

class ServiceBalance {
  const ServiceBalance(this.left, this.total, this.maxExpiry);

  final int left;
  final int total;
  final DateTime? maxExpiry;
}
