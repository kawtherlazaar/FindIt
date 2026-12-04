class Item {
  final int? id;
  final String type; // 'LOST' ou 'FOUND'
  final String title;
  final String description;
  final int categoryId;
  final String? categoryName;
  final String dateOccurred;
  final String area;
  final String? imageUrl;
  final String status; // 'ACTIVE' ou 'CLOSED'
  final int? userId;
  final String? userEmail;
  final String? userFullName;
  final String? userUsername;
  final String? userAvatarUrl;

  Item({
    this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.categoryId,
    this.categoryName,
    required this.dateOccurred,
    required this.area,
    this.imageUrl,
    this.status = 'ACTIVE',
    this.userId,
    this.userEmail,
    this.userFullName,
    this.userUsername,
    this.userAvatarUrl,
  });

  bool get isLost => type.toUpperCase() == 'LOST';
  bool get isFound => type.toUpperCase() == 'FOUND';
  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] != null ? (json['id'] as num).toInt() : null,
      type: json['type'] ?? 'LOST',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      categoryId: json['categoryId'] != null ? (json['categoryId'] as num).toInt() : 8,
      categoryName: json['categoryName'],
      dateOccurred: json['dateOccurred'] ?? DateTime.now().toString().split(' ')[0],
      area: json['area'] ?? '',
      imageUrl: json['imageUrl'] ?? json['photoUrl'] ?? json['storedAs'],
      status: json['status'] ?? 'ACTIVE',
      userId: json['userId'] != null ? (json['userId'] as num).toInt() : json['user']?['id'] != null ? (json['user']['id'] as num).toInt() : null,
      userEmail: json['userEmail'] ?? json['email'] ?? json['user']?['email'],
      userFullName: json['userFullName'] ?? json['user']?['fullName'],
      userUsername: json['username'] ?? json['userUsername'] ?? json['user']?['username'],
      userAvatarUrl: json['userAvatarUrl'] ?? json['userAvatar'] ?? json['user']?['avatarUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'type': type,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'dateOccurred': dateOccurred,
      'area': area,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'status': status,
    };
  }
}
