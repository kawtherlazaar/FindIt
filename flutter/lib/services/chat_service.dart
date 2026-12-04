import '../models/conversation.dart';
import '../models/chat_message.dart';
import 'api_service.dart';

class ChatService {
  static Future<List<Conversation>> getConversations() async {
    try {
      final res = await ApiService.get('/chat/conversations');
      if (res is List) {
        return res.map((e) => Conversation.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<int> getUnreadCount() async {
    try {
      final res = await ApiService.get('/chat/unread-count');
      if (res is Map<String, dynamic> && res.containsKey('unreadCount')) {
        return (res['unreadCount'] as num).toInt();
      }
    } catch (_) {}
    return 0;
  }

  static Future<Conversation> startOrCreateConversation({
    required int targetUserId,
    int? itemId,
    String? initialMessage,
  }) async {
    final body = <String, dynamic>{
      'targetUserId': targetUserId,
      if (itemId != null) 'itemId': itemId,
      if (initialMessage != null && initialMessage.isNotEmpty) 'initialMessage': initialMessage,
    };

    final res = await ApiService.post('/chat/conversations', body);
    if (res is Map<String, dynamic> && res.containsKey('id')) {
      return Conversation.fromJson(res);
    }
    throw Exception('Impossible d\'ouvrir la conversation.');
  }

  static Future<List<ChatMessage>> getMessages(int conversationId) async {
    try {
      final res = await ApiService.get('/chat/conversations/$conversationId/messages');
      if (res is List) {
        return res.map((e) => ChatMessage.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<ChatMessage> sendMessage(int conversationId, String content) async {
    final res = await ApiService.post('/chat/conversations/$conversationId/messages', {
      'content': content.trim(),
    });
    if (res is Map<String, dynamic> && res.containsKey('id')) {
      return ChatMessage.fromJson(res);
    }
    throw Exception('Erreur lors de l\'envoi du message');
  }

  static Future<void> markAsRead(int conversationId) async {
    try {
      await ApiService.put('/chat/conversations/$conversationId/read', {});
    } catch (_) {}
  }
}
