import '../models/post_model.dart';
import '../services/post_service.dart';

class PostRepository {
  PostRepository(this._service);

  final PostService _service;

  Future<List<PostModel>> getFeed() => _service.getFeed();

  Future<List<PostModel>> getUserPosts(String username) => _service.getUserPosts(username);

  Future<({bool liked, int likesCount})> like(int postId) => _service.like(postId);

  Future<({bool liked, int likesCount})> unlike(int postId) => _service.unlike(postId);
}
