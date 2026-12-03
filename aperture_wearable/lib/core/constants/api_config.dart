import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  static const String profileBaseUrl = 'https://aperture-taupe.vercel.app';

  static const String _apiOverride = String.fromEnvironment('API_BASE_URL');
  static const String _storageOverride = String.fromEnvironment('STORAGE_BASE_URL');

  static const String fallbackUsername = String.fromEnvironment(
    'WEAR_PROFILE_USERNAME',
    defaultValue: 'TwistableDoor73',
  );

  static const String authToken = String.fromEnvironment('WEAR_AUTH_TOKEN');

  static String profileUrlFor(String username) =>
      '$profileBaseUrl/${Uri.encodeComponent(username)}';

  static String get apiBaseUrl {
    if (_apiOverride.isNotEmpty) {
      return _apiOverride;
    }
    return '${_localBaseUrl()}/api';
  }

  static String get storageBaseUrl {
    if (_storageOverride.isNotEmpty) {
      return _storageOverride;
    }
    return _localBaseUrl();
  }

  static String _localBaseUrl() {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }
}
