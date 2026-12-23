import 'package:flutter/foundation.dart';

abstract final class DevToolsConfig {
  static const enabled =
      !kReleaseMode && String.fromEnvironment('APP_ENV') != 'production';
}
