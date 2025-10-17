// Chat message model for GeoLabPro application

class ChatMessageModel {
  final String id;
  final String? userId;
  final String message;
  final bool isUser;
  final String? imageUrl;
  final DateTime createdAt;

  ChatMessageModel({
    required this.id,
    this.userId,
    required this.message,
    required this.isUser,
    this.imageUrl,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'],
      userId: json['user_id'],
      message: json['message'],
      isUser: json['is_user'],
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'message': message,
      'is_user': isUser,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
