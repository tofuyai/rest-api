import 'user.dart';

class Comment {
  final int id;
  final int newsId;
  final int userId;
  final String content;
  final DateTime? createdAt;
  final User? user; // The author of the comment

  Comment({
    required this.id,
    required this.newsId,
    required this.userId,
    required this.content,
    this.createdAt,
    this.user,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? 0,
      newsId: int.tryParse(json['news_id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      content: json['content'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}
