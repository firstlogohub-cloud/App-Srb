import 'package:dio/dio.dart';

enum ApiFailureKind {
  connection,
  timeout,
  unauthorized,
  forbidden,
  validation,
  notFound,
  conflict,
  rateLimited,
  server,
  unexpectedFormat,
  notConfigured,
  unknown,
}

abstract final class ApiErrorCode {
  static const invalidPhone = 'invalid_phone';
  static const validationError = 'validation_error';
  static const notRegistered = 'not_registered';
  static const otpInvalid = 'otp_invalid';
  static const otpExpired = 'otp_expired';
  static const tooManyRequests = 'too_many_requests';
  static const invalidToken = 'invalid_token';
  static const notAuthenticated = 'not_authenticated';
  static const accountDisabled = 'account_disabled';
  static const forbidden = 'forbidden';
  static const methodNotAllowed = 'method_not_allowed';
  static const invalidDate = 'invalid_date';
  static const employeeUnavailable = 'employee_unavailable';
  static const slotUnavailable = 'slot_unavailable';
  static const branchClosed = 'branch_closed';
  static const bookingLimit = 'booking_limit';
  static const cancelNotAllowed = 'cancel_not_allowed';
  static const notRateable = 'not_rateable';
  static const alreadyRated = 'already_rated';
  static const requestNotPending = 'request_not_pending';
  static const requestInProgress = 'request_in_progress';
}

class ApiException implements Exception {
  const ApiException(
    this.kind, {
    this.code,
    this.message,
    this.statusCode,
    this.details = const {},
  });

  const ApiException.unexpectedFormat() : this(ApiFailureKind.unexpectedFormat);

  factory ApiException.fromDio(DioException error) {
    final cause = error.error;
    if (cause is ApiException) return cause;
    final response = error.response;
    if (response != null) {
      return ApiException.fromResponse(response.statusCode, response.data);
    }
    return ApiException(switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ApiFailureKind.timeout,
      DioExceptionType.connectionError => ApiFailureKind.connection,
      _ => ApiFailureKind.unknown,
    });
  }

  factory ApiException.fromResponse(int? status, Object? body) {
    String? code;
    String? message;
    var details = const <String, dynamic>{};
    if (body is Map) {
      if (body['code'] case final String value) code = value;
      if (body['message'] case final String value) message = value;
      if (body['details'] case final Map value) {
        details = {for (final e in value.entries) '${e.key}': e.value};
      }
    }
    return ApiException(
      switch (status) {
        400 => ApiFailureKind.validation,
        401 => ApiFailureKind.unauthorized,
        403 => ApiFailureKind.forbidden,
        404 => ApiFailureKind.notFound,
        409 => ApiFailureKind.conflict,
        429 => ApiFailureKind.rateLimited,
        final int s when s >= 500 => ApiFailureKind.server,
        _ => ApiFailureKind.unknown,
      },
      code: code,
      message: message,
      statusCode: status,
      details: details,
    );
  }

  final ApiFailureKind kind;
  final String? code;
  final String? message;
  final int? statusCode;
  final Map<String, dynamic> details;

  bool get isNetwork =>
      kind == ApiFailureKind.connection || kind == ApiFailureKind.timeout;

  bool get endsSession =>
      code == ApiErrorCode.invalidToken ||
      code == ApiErrorCode.notAuthenticated ||
      code == ApiErrorCode.accountDisabled;

  bool get isFinalRejection =>
      code != null &&
      code != ApiErrorCode.requestInProgress &&
      (const {
            ApiErrorCode.bookingLimit,
            ApiErrorCode.tooManyRequests,
            ApiErrorCode.forbidden,
            ApiErrorCode.accountDisabled,
            ApiErrorCode.methodNotAllowed,
          }.contains(code) ||
          const {
            ApiFailureKind.validation,
            ApiFailureKind.notFound,
            ApiFailureKind.conflict,
          }.contains(kind));

  bool get isBusinessRejection =>
      isFinalRejection &&
      (code == ApiErrorCode.bookingLimit ||
          kind != ApiFailureKind.rateLimited &&
              kind != ApiFailureKind.forbidden &&
              code != ApiErrorCode.methodNotAllowed);

  bool get outcomeUnknown =>
      isNetwork ||
      kind == ApiFailureKind.server ||
      kind == ApiFailureKind.unexpectedFormat ||
      kind == ApiFailureKind.unknown ||
      (code == null && statusCode != null) ||
      code == ApiErrorCode.requestInProgress;

  @override
  String toString() => 'ApiException(${kind.name}, $statusCode, $code)';
}
