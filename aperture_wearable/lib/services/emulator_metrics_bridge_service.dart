import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/sensor_metrics.dart';
import '../models/user_profile.dart';

class EmulatorMetricsBridgeService {
  HttpServer? _server;
  SensorMetrics _latest = SensorMetrics.initial();
  UserProfile? _syncedProfile;

  final StreamController<UserProfile> _profileController =
      StreamController<UserProfile>.broadcast();

  bool get isRunning => _server != null;
  UserProfile? get syncedProfile => _syncedProfile;
  Stream<UserProfile> get profileStream => _profileController.stream;

  Future<void> start({int port = 8787}) async {
    if (_server != null) {
      return;
    }

    _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    _server!.listen(_handleRequest);
  }

  void publish(SensorMetrics metrics) {
    _latest = metrics;
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  Future<void> dispose() async {
    await stop();
    await _profileController.close();
  }

  Future<void> _handleRequest(HttpRequest request) async {
    request.response.headers.set(HttpHeaders.contentTypeHeader, 'application/json');

    if (request.uri.path == '/health') {
      request.response.write(jsonEncode(<String, dynamic>{
        'ok': true,
        'service': 'aperture_wearable_emulator_bridge',
      }));
      request.response.close();
      return;
    }

    if (request.uri.path == '/metrics') {
      request.response.write(jsonEncode(<String, dynamic>{
        'lux': _latest.lux,
        'temperature': _latest.temperature,
        'steps': _latest.totalSteps,
        'timestamp': _latest.timestamp.toIso8601String(),
      }));
      request.response.close();
      return;
    }

    if (request.uri.path == '/profile' && request.method == 'GET') {
      request.response.write(jsonEncode(<String, dynamic>{
        'profile': _syncedProfile == null
            ? null
            : <String, dynamic>{
                'fullName': _syncedProfile!.fullName,
                'username': _syncedProfile!.username,
                'avatarUrl': _syncedProfile!.avatarUrl,
                'followers': _syncedProfile!.followers,
                'likes': _syncedProfile!.likes,
                'profileUrl': _syncedProfile!.profileUrl,
              },
      }));
      request.response.close();
      return;
    }

    if (request.uri.path == '/profile' && request.method == 'POST') {
      final body = await utf8.decoder.bind(request).join();
      final dynamic decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        request.response.statusCode = HttpStatus.badRequest;
        request.response.write(jsonEncode(<String, dynamic>{'error': 'Invalid payload'}));
        request.response.close();
        return;
      }

      final profile = UserProfile(
        fullName: decoded['fullName']?.toString() ?? '',
        username: decoded['username']?.toString() ?? '',
        avatarUrl: decoded['avatarUrl']?.toString() ?? '',
        followers: (decoded['followers'] as num?)?.toInt() ?? 0,
        likes: (decoded['likes'] as num?)?.toInt() ?? 0,
        profileUrl: decoded['profileUrl']?.toString() ?? '',
      );

      if (profile.username.isNotEmpty) {
        _syncedProfile = profile;
        _profileController.add(profile);
      }

      request.response.write(jsonEncode(<String, dynamic>{'ok': true}));
      request.response.close();
      return;
    }

    request.response.statusCode = HttpStatus.notFound;
    request.response.write(jsonEncode(<String, dynamic>{
      'error': 'Not found',
    }));
    request.response.close();
  }
}
