import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _apiOverride = String.fromEnvironment('API_BASE_URL');
  static const String _storageOverride = String.fromEnvironment('STORAGE_BASE_URL');

  static String get apiBaseUrl {
    if (_apiOverride.isNotEmpty) {
      return _apiOverride;
    }
    return '${_localBaseUrl()}/api';
  }

  static String get storageBaseUrl {
    if (_storageOverride.isNotEmpty) {
      return _storageOverride.replaceAll(RegExp(r'/+$'), '');
    }

    if (_apiOverride.isNotEmpty) {
      final uri = Uri.parse(_apiOverride);
      final pathSegments = uri.pathSegments
          .where((segment) => segment.isNotEmpty)
          .toList();
      if (pathSegments.isNotEmpty && pathSegments.last == 'api') {
        pathSegments.removeLast();
      }
      final basePath = pathSegments.isEmpty ? '' : '/${pathSegments.join('/')}';
      return uri.replace(path: basePath).toString().replaceAll(RegExp(r'/+$'), '');
    }

    return _localBaseUrl();
  }

  static String _localBaseUrl() {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }
    if (Platform.isAndroid) {
      // Android emulator maps host localhost to 10.0.2.2.
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  // Use the Wear OS advertised service UUID. Override with --dart-define if needed.
  static const String bleServiceUuid = String.fromEnvironment(
    'BLE_SERVICE_UUID',
    defaultValue: '0000fa00-0000-1000-8000-00805f9b34fb',
  );

  static const String wearableBridgeMetricsUrl = String.fromEnvironment(
    'WEARABLE_BRIDGE_METRICS_URL',
    defaultValue: 'http://10.0.2.2:8787/metrics',
  );

  static const String wearableBridgeProfileUrl = String.fromEnvironment(
    'WEARABLE_BRIDGE_PROFILE_URL',
    defaultValue: 'http://10.0.2.2:8787/profile',
  );
}
