import 'package:flutter/foundation.dart';

import '../models/post_model.dart';
import '../repositories/post_repository.dart';
import '../services/api_client.dart';

class FeedProvider extends ChangeNotifier {
  FeedProvider(this._postRepository);

  final PostRepository _postRepository;

  List<PostModel> _posts = [];
  bool _loading = false;
  String? _error;

  List<PostModel> get posts => _posts;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchFeed() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _posts = await _postRepository.getFeed();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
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
    final optimisticCount = optimisticLiked ? current.likesCount + 1 : (current.likesCount - 1).clamp(0, 99999999);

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
