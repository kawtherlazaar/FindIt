class AppUser {
  final int? id;
  final String fullName;
  final String username;
  final String email;
  final String? phoneNumber;
  final String? avatarUrl;
  final String? createdAt;

  AppUser({
    this.id,
    required this.fullName,
    required this.username,
    required this.email,
    this.phoneNumber,
    this.avatarUrl,
    this.createdAt,
  });

  String get formattedUsername => username.startsWith('@') ? username : '@$username';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawUsername = json['username'] ?? json['email']?.split('@')?[0] ?? 'user';
    return AppUser(
      id: json['id'] != null ? (json['id'] as num).toInt() : null,
      fullName: json['fullName'] ?? json['name'] ?? '',
      username: rawUsername.replaceAll(RegExp(r'^@'), ''),
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'] ?? json['phone'],
      avatarUrl: json['avatarUrl'],
      createdAt: json['createdAt'],
    );
  }

  factory AppUser.fromPublicJson(Map<String, dynamic> json) {
    final rawUsername = json['username'] ?? 'user';
    return AppUser(
      id: json['id'] != null ? (json['id'] as num).toInt() : null,
      fullName: json['fullName'] ?? json['name'] ?? '',
      username: rawUsername.replaceAll(RegExp(r'^@'), ''),
      email: '', // Masqué pour les profils publics
      avatarUrl: json['avatarUrl'],
      createdAt: json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'fullName': fullName,
      'username': username,
      'email': email,
      if (phoneNumber != null) 'phone': phoneNumber,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };
  }
}
