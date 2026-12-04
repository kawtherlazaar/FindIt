class Claim {
  final int? id;
  final int itemId;
  final String itemTitle;
  final String itemType;
  final String message;
  final String status; // 'PENDING', 'ACCEPTED', 'REJECTED', 'COMPLETED', 'CANCELLED'
  final String createdAt;
  final String? applicantEmail;
  final String? applicantName;

  Claim({
    this.id,
    required this.itemId,
    required this.itemTitle,
    required this.itemType,
    required this.message,
    this.status = 'PENDING',
    required this.createdAt,
    this.applicantEmail,
    this.applicantName,
  });

  factory Claim.fromJson(Map<String, dynamic> json) {
    return Claim(
      id: json['id'] != null ? (json['id'] as num).toInt() : null,
      itemId: json['itemId'] != null ? (json['itemId'] as num).toInt() : 0,
      itemTitle: json['itemTitle'] ?? json['item']?['title'] ?? 'Objet',
      itemType: json['itemType'] ?? json['item']?['type'] ?? 'FOUND',
      message: json['message'] ?? '',
      status: json['status'] ?? 'PENDING',
      createdAt: json['createdAt'] ?? DateTime.now().toString().split(' ')[0],
      applicantEmail: json['applicantEmail'],
      applicantName: json['applicantName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'itemId': itemId,
      'itemTitle': itemTitle,
      'itemType': itemType,
      'message': message,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
