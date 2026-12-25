import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const String productionBaseUrl = 'https://eportapi.eportline.com/api';

  static String get baseUrl {
    if (kReleaseMode) {
      return productionBaseUrl;
    }

    const fromEnv = String.fromEnvironment('API_BASE_URL');

    if (fromEnv.isNotEmpty) {
      return _stripTrailingSlash(fromEnv);
    }

    return productionBaseUrl;
  }

  static String _stripTrailingSlash(String value) {
    return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
  }
}
