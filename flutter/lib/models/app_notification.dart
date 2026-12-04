class AppNotification {
  final int id;
  final String title;
  final String body;
  final String date;
  final bool isRead;
  final String type; // 'MATCH', 'CLAIM', 'SYSTEM'

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.isRead = false,
    required this.type,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] != null ? (json['id'] as num).toInt() : 0,
      title: json['title'] ?? '',
      body: json['body'] ?? json['message'] ?? '',
      date: json['date'] ?? json['createdAt'] ?? '',
      isRead: json['isRead'] ?? false,
      type: json['type'] ?? 'SYSTEM',
    );
  }
}
