import 'package:flutter/foundation.dart';

import '../models/direct_message_model.dart';
import '../services/api_client.dart';
import '../services/message_service.dart';

class MessageProvider extends ChangeNotifier {
  MessageProvider(this._service);

  final MessageService _service;

  List<MessageInboxItem> _inbox = [];
  List<DirectMessageModel> _conversation = [];
  bool _inboxLoading = false;
  bool _conversationLoading = false;
  bool _sending = false;
  String? _inboxError;
  String? _conversationError;

  List<MessageInboxItem> get inbox => _inbox;
  List<DirectMessageModel> get conversation => _conversation;
  bool get inboxLoading => _inboxLoading;
  bool get conversationLoading => _conversationLoading;
  bool get sending => _sending;
  String? get inboxError => _inboxError;
  String? get conversationError => _conversationError;

  Future<void> loadInbox() async {
    if (_inboxLoading) {
      return;
    }

    _inboxLoading = true;
    _inboxError = null;
    notifyListeners();

    try {
      _inbox = await _service.getInbox();
    } on ApiException catch (e) {
      _inboxError = e.message;
    } finally {
      _inboxLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadConversation(int userId) async {
    if (_conversationLoading) {
      return;
    }

    _conversationLoading = true;
    _conversationError = null;
    notifyListeners();

    try {
      _conversation = await _service.getConversation(userId);
      await _service.markAsRead(userId);
      await loadInbox();
    } on ApiException catch (e) {
      _conversationError = e.message;
    } finally {
      _conversationLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshConversation(int userId) async {
    if (_conversationLoading) {
      return;
    }

    _conversationLoading = true;
    try {
      final lastId = _conversation.isEmpty ? null : _conversation.last.id;
      final newMessages = await _service.getConversation(userId, afterId: lastId);
      if (newMessages.isNotEmpty) {
        final knownIds = _conversation.map((message) => message.id).toSet();
        _conversation = [
          ..._conversation,
          ...newMessages.where((message) => !knownIds.contains(message.id)),
        ];
        await _service.markAsRead(userId);
        await loadInbox();
      }
      _conversationError = null;
    } on ApiException catch (e) {
      _conversationError = e.message;
    } finally {
      _conversationLoading = false;
      notifyListeners();
    }
  }

  Future<bool> send(int recipientId, String body) async {
    _sending = true;
    notifyListeners();
    try {
      final message = await _service.send(recipientId: recipientId, body: body);
      _conversation = [..._conversation, message];
      await loadInbox();
      return true;
    } on ApiException catch (e) {
      _conversationError = e.message;
      return false;
    } finally {
      _sending = false;
      notifyListeners();
    }
  }
}
