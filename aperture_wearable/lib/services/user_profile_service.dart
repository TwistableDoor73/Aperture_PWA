import '../core/constants/api_config.dart';
import '../models/user_profile.dart';
import '../utils/media_url.dart';
import 'api_client.dart';

abstract class UserProfileService {
  Future<UserProfile> getConnectedUser();
}

class MockMobileSyncUserProfileService implements UserProfileService {
  MockMobileSyncUserProfileService()
      : _client = ApiClient(
          baseUrl: ApiConfig.apiBaseUrl,
          tokenProvider: () async => ApiConfig.authToken.isEmpty ? null : ApiConfig.authToken,
        );

  final ApiClient _client;

  @override
  Future<UserProfile> getConnectedUser() async {
    final userJson = await _resolveUserJson();
    final username = userJson['username']?.toString() ?? ApiConfig.fallbackUsername;
    final name = userJson['name']?.toString() ?? username;
    final followers = (userJson['followers_count'] as num?)?.toInt() ?? 0;

    final avatarPath = userJson['avatar']?.toString();
    final avatarUrl = mediaUrl(avatarPath);

    final likes = await _resolveTotalLikes(username);

    return UserProfile(
      fullName: name,
      username: username,
      avatarUrl: avatarUrl,
      followers: followers,
      likes: likes,
      profileUrl: 'https://aperture.app/u/$username',
    );
  }

  Future<Map<String, dynamic>> _resolveUserJson() async {
    try {
      final me = await _client.get('/me');
      if (me is Map<String, dynamic> && (me['username']?.toString().isNotEmpty ?? false)) {
        return me;
      }
    } catch (_) {
      // Fallback to username lookup when token is not available on wearable.
    }

    final profile = await _client.get('/users/${ApiConfig.fallbackUsername}');
    if (profile is! Map<String, dynamic>) {
      throw ApiException('Invalid user profile response');
    }
    return profile;
  }

  Future<int> _resolveTotalLikes(String username) async {
    try {
      final posts = await _client.get('/posts', query: <String, String>{'username': username});
      if (posts is! List) {
        return 0;
      }

      return posts.whereType<Map<String, dynamic>>().fold<int>(0, (total, post) {
        final likes = (post['likes_count'] as num?)?.toInt() ?? 0;
        return total + likes;
      });
    } catch (_) {
      return 0;
    }
  }
}
