import 'package:flutter/foundation.dart';

import '../models/post_model.dart';
import '../models/user_model.dart';
import '../repositories/post_repository.dart';
import '../repositories/user_repository.dart';
import '../services/api_client.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._userRepository, this._postRepository);

  final UserRepository _userRepository;
  final PostRepository _postRepository;

  ProfileProvider createSession() {
    return ProfileProvider(_userRepository, _postRepository);
  }

  UserModel? _profile;
  List<PostModel> _posts = [];
  bool _loading = false;
  String? _error;

  UserModel? get profile => _profile;
  List<PostModel> get posts => _posts;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadProfile(String username) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _profile = await _userRepository.getUserProfile(username);
      _posts = await _postRepository.getUserPosts(username);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFollow() async {
    final p = _profile;
    if (p == null) {
      return;
    }

    final shouldFollow = !p.isFollowedByAuthUser;

    _profile = p.copyWith(
      isFollowedByAuthUser: shouldFollow,
      followersCount: shouldFollow ? p.followersCount + 1 : (p.followersCount - 1).clamp(0, 99999999),
    );
    notifyListeners();

    try {
      if (shouldFollow) {
        await _userRepository.follow(p.id);
      } else {
        await _userRepository.unfollow(p.id);
      }
    } on ApiException {
      _profile = p;
      notifyListeners();
    }
  }

  Future<void> toggleLike(PostModel post) async {
    final index = _posts.indexWhere((p) => p.id == post.id);
    if (index == -1) {
      return;
    }

    final current = _posts[index];
    final optimisticLiked = !current.likedByCurrentUser;
    final optimisticCount = optimisticLiked
        ? current.likesCount + 1
        : (current.likesCount - 1).clamp(0, 99999999);

    _posts[index] = current.copyWith(
      likedByCurrentUser: optimisticLiked,
      likesCount: optimisticCount,
    );
    notifyListeners();

    try {
      final result = current.likedByCurrentUser
          ? await _postRepository.unlike(current.id)
          : await _postRepository.like(current.id);

      _posts[index] = _posts[index].copyWith(
        likedByCurrentUser: result.liked,
        likesCount: result.likesCount,
      );
      notifyListeners();
    } on ApiException {
      _posts[index] = current;
      notifyListeners();
    }
  }
}
