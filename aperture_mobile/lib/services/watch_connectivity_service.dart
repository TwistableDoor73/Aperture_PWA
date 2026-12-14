import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class WatchConnectivityService {
  static const MethodChannel _channel = MethodChannel(
    'aperture/watch_connectivity',
  );

  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<bool> updateProfile({
    required String fullName,
    required String username,
    required String avatarUrl,
    required int followers,
    required int posts,
    required String profileUrl,
  }) async {
    if (!_isIOS) {
      return false;
    }

    return await _channel.invokeMethod<bool>('updateProfile', {
          'fullName': fullName,
          'username': username,
          'avatarUrl': avatarUrl,
          'followers': followers,
          'posts': posts,
          'profileUrl': profileUrl,
        }) ??
        false;
  }

  Future<bool> clearProfile() async {
    if (!_isIOS) {
      return false;
    }

    return await _channel.invokeMethod<bool>('clearProfile') ?? false;
  }
}
