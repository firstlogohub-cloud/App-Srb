import 'package:flutter/foundation.dart';

enum AppEnvironment { development, staging, production }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.baseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.sendTimeout = const Duration(seconds: 20),
    this.receiveTimeout = const Duration(seconds: 20),
  });

  factory AppConfig.fromEnvironment() => AppConfig.resolve(
    environment: const String.fromEnvironment('APP_ENV'),
    baseUrl: const String.fromEnvironment('API_BASE_URL'),
    release: kReleaseMode,
  );

  factory AppConfig.resolve({
    required String environment,
    required String baseUrl,
    required bool release,
  }) {
    final selected = switch (environment) {
      'development' => AppEnvironment.development,
      'staging' => AppEnvironment.staging,
      'production' => AppEnvironment.production,
      '' when release => AppEnvironment.production,
      _ => null,
    };
    final String? url;
    if (selected == AppEnvironment.production) {
      url = baseUrl.isEmpty || _trySecure(baseUrl) == productionUrl
          ? productionUrl
          : null;
    } else if (selected == null || release) {
      url = null;
    } else {
      final candidate = _trySecure(baseUrl);
      url = candidate == null || _isProductionHost(candidate)
          ? null
          : candidate;
    }
    return AppConfig(
      environment: selected ?? AppEnvironment.development,
      baseUrl: url,
    );
  }

  static const productionUrl = 'https://app.srbapp.com/api/customer/v1/';

  final AppEnvironment environment;
  final String? baseUrl;
  final Duration connectTimeout;
  final Duration sendTimeout;
  final Duration receiveTimeout;

  bool get isDevelopment => environment == AppEnvironment.development;

  bool get isProduction => environment == AppEnvironment.production;

  String get storageNamespace {
    final url = baseUrl;
    if (isProduction) return '';
    if (url == null) return 'unconfigured/';
    return '${environment.name}/${Uri.parse(url).authority}/';
  }

  static bool _isProductionHost(String url) {
    final host = Uri.parse(url).host.toLowerCase();
    return (host.endsWith('.') ? host.substring(0, host.length - 1) : host) ==
        Uri.parse(productionUrl).host;
  }

  static String? _trySecure(String url) {
    try {
      return secureBaseUrl(url);
    } on ArgumentError {
      return null;
    }
  }

  static String secureBaseUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw ArgumentError.value(url, 'API_BASE_URL', 'must be an HTTPS URL');
    }
    return url.endsWith('/') ? url : '$url/';
  }
}
