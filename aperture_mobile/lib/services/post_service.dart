import '../models/post_model.dart';
import 'api_client.dart';

class PostService {
  PostService(this._client);

  final ApiClient _client;

  Future<List<PostModel>> getFeed() async {
    final json = await _client.get('/posts', query: const {'feed': 'true'});
    return _toPosts(json);
  }

  Future<List<PostModel>> getUserPosts(String username) async {
    final json = await _client.get('/posts', query: {'username': username});
    return _toPosts(json);
  }

  Future<PostModel> getPost(int id) async {
    final json = await _client.get('/posts/$id');
    if (json is! Map<String, dynamic>) {
      throw ApiException('Invalid post response');
    }
    return PostModel.fromJson(json);
  }

  Future<({bool liked, int likesCount})> like(int postId) async {
    final json = await _client.post('/likes', body: {'post_id': postId});
    if (json is! Map<String, dynamic>) {
      throw ApiException('Invalid like response');
    }
    return (
      liked: json['liked'] == true,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
    );
  }

  Future<({bool liked, int likesCount})> unlike(int postId) async {
    final json = await _client.delete('/likes/$postId');
    if (json is! Map<String, dynamic>) {
      throw ApiException('Invalid unlike response');
    }
    return (
      liked: json['liked'] == true,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
    );
  }

  List<PostModel> _toPosts(dynamic json) {
    if (json is! List) {
      throw ApiException('Invalid posts response');
    }
    return json
        .whereType<Map<String, dynamic>>()
        .map(PostModel.fromJson)
        .toList();
  }
}
