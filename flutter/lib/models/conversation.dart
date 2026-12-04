import 'app_user.dart';

class Conversation {
  final int id;
  final AppUser otherUser;
  final int? itemId;
  final String? itemTitle;
  final String? itemType;
  final String? lastMessage;
  final String? lastMessageAt;
  final int unreadCount;

  Conversation({
    required this.id,
    required this.otherUser,
    this.itemId,
    this.itemTitle,
    this.itemType,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? itemData;
    if (json['item'] is Map<String, dynamic>) {
      itemData = json['item'];
    }

    return Conversation(
      id: (json['id'] as num).toInt(),
      otherUser: AppUser.fromPublicJson(json['otherUser'] ?? {}),
      itemId: itemData != null && itemData['id'] != null ? (itemData['id'] as num).toInt() : null,
      itemTitle: itemData?['title'],
      itemType: itemData?['type'],
      lastMessage: json['lastMessage'],
      lastMessageAt: json['lastMessageAt'],
      unreadCount: json['unreadCount'] != null ? (json['unreadCount'] as num).toInt() : 0,
    );
  }
}
