import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../storage/session_manager.dart';
import 'api_exception.dart';
import 'api_interceptor.dart';

class ApiClient {
  ApiClient({
    required AppConfig config,
    required SessionManager session,
    required String Function() languageCode,
    HttpClientAdapter? adapter,
  }) : _configured = config.baseUrl != null,
       _dio = Dio(_options(config)) {
    final refreshDio = Dio(_options(config));
    if (adapter != null) {
      _dio.httpClientAdapter = adapter;
      refreshDio.httpClientAdapter = adapter;
    }
    _auth = ApiInterceptor(
      dio: _dio,
      refreshDio: refreshDio,
      session: session,
      languageCode: languageCode,
    );
    _dio.interceptors.add(_auth);
    if (kDebugMode && config.isDevelopment) {
      _dio.interceptors.add(DevelopmentLogInterceptor());
    }
  }

  static BaseOptions _options(AppConfig config) => BaseOptions(
    baseUrl: config.baseUrl ?? '',
    followRedirects: config.isProduction,
    connectTimeout: config.connectTimeout,
    sendTimeout: config.sendTimeout,
    receiveTimeout: config.receiveTimeout,
    contentType: Headers.jsonContentType,
    headers: const {'Accept': 'application/json'},
  );

  final bool _configured;
  final Dio _dio;
  late final ApiInterceptor _auth;

  Future<AuthTokens>? get pendingExchange => _auth.pendingExchange;

  Future<AuthTokens> exchange(AuthTokens current) => _auth.exchange(current);

  Future<Object?> get(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool anonymous = false,
  }) => _send('POST', path, body: body, headers: headers, anonymous: anonymous);

  Future<Object?> put(String path, {Map<String, dynamic>? body}) =>
      _send('PUT', path, body: body);

  Future<Object?> patch(String path, {Map<String, dynamic>? body}) =>
      _send('PATCH', path, body: body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool anonymous = false,
  }) async {
    if (!_configured) {
      throw const ApiException(ApiFailureKind.notConfigured);
    }
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: headers,
          sendTimeout: body == null ? Duration.zero : null,
          extra: {RequestExtras.anonymous: anonymous},
        ),
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
