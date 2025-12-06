import 'comment.dart';

class News {
  final int id;
  final String title;
  final String content;
  final String? image;
  final DateTime? createdAt;
  final List<Comment> comments;

  News({
    required this.id,
    required this.title,
    required this.content,
    this.image,
    this.createdAt,
    this.comments = const [],
  });

  factory News.fromJson(Map<String, dynamic> json) {
    var list = json['comments'] as List?;
    List<Comment> commentsList = list != null
        ? list.map((i) => Comment.fromJson(i)).toList()
        : [];

    return News(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'No Title',
      content: json['content'] ?? 'No Content',
      image: json['image'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      comments: commentsList,
    );
  }
}
