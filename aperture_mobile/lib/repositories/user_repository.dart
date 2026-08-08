import '../models/user_model.dart';
import '../services/user_service.dart';

class UserRepository {
  UserRepository(this._service);

  final UserService _service;

  Future<UserModel> getCurrentUser() => _service.getCurrentUser();

  Future<UserModel> getUserProfile(String username) => _service.getUserProfile(username);

  Future<List<UserModel>> searchUsers(String query) => _service.searchUsers(query);

  Future<void> follow(int userId) => _service.follow(userId);

  Future<void> unfollow(int userId) => _service.unfollow(userId);
}
