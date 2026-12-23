import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../storage/session_manager.dart';
import '../utils/idempotency_key.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';
import 'api_response.dart';

abstract final class RequestExtras {
  static const anonymous = 'anonymous';
  static const retried = 'retried';
  static const accessToken = 'accessToken';
}

class ApiInterceptor extends Interceptor {
  ApiInterceptor({
    required this._dio,
    required this._refreshDio,
    required this._session,
    required this._languageCode,
  });

  static const freshnessKey = '_';

  final Dio _dio;
  final Dio _refreshDio;
  final SessionManager _session;
  final String Function() _languageCode;
  Future<AuthTokens>? _refreshing;
  Future<AuthTokens>? _exchanging;

  Future<AuthTokens>? get pendingExchange => _exchanging;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _languageCode();
    if (options.method == 'GET') {
      options.queryParameters = {
        ...options.queryParameters,
        freshnessKey: newIdempotencyKey(),
      };
    }
    if (options.extra[RequestExtras.anonymous] != true) {
      final token = _session.tokens?.access;
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
        options.extra[RequestExtras.accessToken] = token;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final failure = ApiException.fromDio(err);
    if (request.extra[RequestExtras.anonymous] == true ||
        !failure.endsSession) {
      return handler.next(err);
    }
    final usedToken = request.extra[RequestExtras.accessToken];
    if (failure.code != ApiErrorCode.invalidToken ||
        request.extra[RequestExtras.retried] == true) {
      if (usedToken == _session.tokens?.access) await _session.expire();
      return handler.next(err);
    }
    try {
      final current = _session.tokens;
      if (current == null) return handler.next(err);
      if (current.access == usedToken) {
        await (_refreshing ??= _refresh(current));
      }
      request.extra[RequestExtras.retried] = true;
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on ApiException catch (e) {
      handler.reject(DioException(requestOptions: request, error: e));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<AuthTokens> _refresh(AuthTokens current) async {
    try {
      final tokens = await (_exchanging = exchange(current));
      if (!identical(_session.tokens, current)) {
        throw const ApiException(
          ApiFailureKind.unauthorized,
          code: ApiErrorCode.notAuthenticated,
        );
      }
      await _session.save(tokens);
      return tokens;
    } on ApiException catch (failure) {
      if (failure.endsSession && identical(_session.tokens, current)) {
        await _session.expire();
      }
      rethrow;
    } finally {
      _refreshing = null;
      _exchanging = null;
    }
  }

  Future<AuthTokens> exchange(AuthTokens current) async {
    try {
      final response = await _refreshDio.post<dynamic>(
        ApiEndpoints.tokenRefresh,
        data: {'refresh': current.refresh},
        options: Options(headers: {'Accept-Language': _languageCode()}),
      );
      final json = JsonReader.of(response.data);
      return AuthTokens(
        access: json.string('access'),
        refresh: json.string('refresh'),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

class DevelopmentLogInterceptor extends Interceptor {
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log(response.requestOptions, '${response.statusCode}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(err.requestOptions, '${ApiException.fromDio(err)}');
    handler.next(err);
  }

  void _log(RequestOptions request, String outcome) {
    if (!kDebugMode) return;
    final path = request.path.replaceAll(RegExp(r'\d+(-\d+)?'), ':id');
    debugPrint('${request.method} $path $outcome');
  }
}
