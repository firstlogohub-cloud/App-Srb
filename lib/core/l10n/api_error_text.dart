import '../data/app_store.dart';
import '../data/booking_attempts.dart';
import '../network/api_exception.dart';
import '../pending/pending_backend.dart';
import 'app_strings.dart';

String apiErrorText(AppStrings t, ApiException error) {
  if (error is PendingFeatureException) return t.pendingFeature;
  if (error.kind == ApiFailureKind.notConfigured) return t.backendMissing;
  if (error is AttemptNotSaved) return t.notSent;
  if (error is RequestStillRunning) return t.requestRunning;
  if (error is EarlierBookingFound) return t.earlierBooked;
  if (error.kind == ApiFailureKind.timeout) return t.timeoutErr;
  if (error.isNetwork) return t.netErr;
  final message = error.message?.trim() ?? '';
  final text = message.isEmpty ? t.genericErr : message;
  if (error.code != ApiErrorCode.validationError) return text;
  return [text, ..._reasons(error.details)].join('\n');
}

Iterable<String> _reasons(Object? value) => switch (value) {
  final String reason when reason.trim().isNotEmpty => [reason.trim()],
  final List<dynamic> list => list.expand(_reasons),
  final Map<dynamic, dynamic> map => map.values.expand(_reasons),
  _ => const [],
};
