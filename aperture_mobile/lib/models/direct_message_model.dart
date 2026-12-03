import 'user_model.dart';

class DirectMessageModel {
  const DirectMessageModel({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.body,
    this.createdAt,
    this.readAt,
    this.sender,
    this.recipient,
  });

  final int id;
  final int senderId;
  final int recipientId;
  final String body;
  final String? createdAt;
  final String? readAt;
  final UserModel? sender;
  final UserModel? recipient;

  factory DirectMessageModel.fromJson(Map<String, dynamic> json) {
    return DirectMessageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      senderId: (json['sender_id'] as num?)?.toInt() ?? 0,
      recipientId: (json['recipient_id'] as num?)?.toInt() ?? 0,
      body: json['body']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
      readAt: json['read_at']?.toString(),
      sender: json['sender'] is Map<String, dynamic>
          ? UserModel.fromJson(json['sender'] as Map<String, dynamic>)
          : null,
      recipient: json['recipient'] is Map<String, dynamic>
          ? UserModel.fromJson(json['recipient'] as Map<String, dynamic>)
          : null,
    );
  }
}

class MessageInboxItem {
  const MessageInboxItem({
    required this.user,
    required this.lastMessage,
    required this.unreadCount,
  });

  final UserModel user;
  final DirectMessageModel lastMessage;
  final int unreadCount;

  factory MessageInboxItem.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    final message = json['last_message'];
    if (user is! Map<String, dynamic> || message is! Map<String, dynamic>) {
      throw const FormatException('Invalid inbox message response');
    }

    return MessageInboxItem(
      user: UserModel.fromJson(user),
      lastMessage: DirectMessageModel.fromJson(message),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}
