import '../models/direct_message_model.dart';
import 'api_client.dart';

class MessageService {
  MessageService(this._client);

  final ApiClient _client;

  Future<List<MessageInboxItem>> getInbox() async {
    final json = await _client.get('/messages');
    if (json is! List) {
      throw ApiException('Invalid messages inbox response');
    }
    return json
        .whereType<Map<String, dynamic>>()
        .map(MessageInboxItem.fromJson)
        .toList();
  }

  Future<List<DirectMessageModel>> getConversation(
    int userId, {
    int? afterId,
  }) async {
    final json = await _client.get(
      '/messages/$userId',
      query: afterId == null ? null : {'after_id': '$afterId'},
    );
    if (json is! Map<String, dynamic> || json['data'] is! List) {
      throw ApiException('Invalid conversation response');
    }
    return (json['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(DirectMessageModel.fromJson)
        .toList();
  }

  Future<DirectMessageModel> send({
    required int recipientId,
    required String body,
  }) async {
    final json = await _client.post('/messages', body: {
      'recipient_id': recipientId,
      'body': body,
    });
    if (json is! Map<String, dynamic>) {
      throw ApiException('Invalid sent message response');
    }
    return DirectMessageModel.fromJson(json);
  }

  Future<void> markAsRead(int userId) async {
    await _client.patch('/messages/$userId/read');
  }
}
