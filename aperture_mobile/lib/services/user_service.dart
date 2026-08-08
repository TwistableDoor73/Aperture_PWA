import '../models/user_model.dart';
import 'api_client.dart';

class UserService {
  UserService(this._client);

  final ApiClient _client;

  Future<UserModel> getCurrentUser() async {
    final json = await _client.get('/me');
    if (json is! Map<String, dynamic>) {
      throw ApiException('Invalid profile response');
    }
    return UserModel.fromJson(json);
  }

  Future<UserModel> getUserProfile(String username) async {
    final json = await _client.get('/users/$username');
    if (json is! Map<String, dynamic>) {
      throw ApiException('Invalid user profile response');
    }
    return UserModel.fromJson(json);
  }

  Future<List<UserModel>> searchUsers(String query) async {
    final json = await _client.get('/users/search', query: {'q': query});
    if (json is! List) {
      throw ApiException('Invalid search response');
    }
    return json
        .whereType<Map<String, dynamic>>()
        .map(UserModel.fromJson)
        .toList();
  }

  Future<void> follow(int userId) async {
    await _client.post('/follow/$userId');
  }

  Future<void> unfollow(int userId) async {
    await _client.delete('/follow/$userId');
  }
}
